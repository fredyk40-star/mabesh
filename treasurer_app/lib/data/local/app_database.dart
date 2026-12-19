import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

part 'app_database.g.dart';

/// Member records cached locally for offline-first access.
///
/// `status` stays `pending` until the sync engine receives the server-assigned
/// `member_code` (GMPC-0001). Until then the UI shows a "Pending ID" badge.
@DataClassName('Member')
class Members extends Table {
  TextColumn get id => text()();
  TextColumn get memberCode => text().nullable()();
  TextColumn get fullName => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get groupName => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get photoUrl => text().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant('pending'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Welfare contributions. One row per member per year/month; voided rows are
/// never deleted — they are kept for audit with a reason.
@DataClassName('WelfarePayment')
class WelfarePayments extends Table {
  TextColumn get id => text()();
  TextColumn get memberId => text()();
  IntColumn get welfareYear => integer()();
  IntColumn get month => integer().withDefault(const Constant(1))();
  RealColumn get amount => real().withDefault(const Constant(20))();
  TextColumn get status => text().withDefault(const Constant('paid'))();
  TextColumn get recordedBy => text().nullable()();
  TextColumn get voidReason => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get idempotencyKey => text().nullable()();
  DateTimeColumn get paidAt => dateTime()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One welfare configuration per calendar year.
@DataClassName('WelfareSetting')
class WelfareSettings extends Table {
  IntColumn get year => integer()();
  RealColumn get monthlyAmount => real()();
  RealColumn get annualTarget => real()();
  BoolColumn get carryOverUnpaid =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get registrationLinkActive =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get configuredAt => dateTime()();

  @override
  Set<Column> get primaryKey => {year};
}

/// Pending writes waiting to be pushed to Supabase when online.
@DataClassName('SyncOutboxItem')
class SyncOutbox extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local SQLite database for the treasurer app.
@DriftDatabase(
  tables: [Members, WelfarePayments, WelfareSettings, SyncOutbox],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  static final _uuid = const Uuid();

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Phase 1 databases are upgraded in place — no setup is lost.
            await m.addColumn(members, members.memberCode);
            await m.addColumn(members, members.groupName);
            await m.addColumn(members, members.photoUrl);
            await m.addColumn(members, members.status);
            await m.addColumn(members, members.updatedAt);
            await m.addColumn(welfarePayments, welfarePayments.month);
            await m.addColumn(welfarePayments, welfarePayments.status);
            await m.addColumn(welfarePayments, welfarePayments.recordedBy);
            await m.addColumn(welfarePayments, welfarePayments.voidReason);
            await m.addColumn(welfarePayments, welfarePayments.idempotencyKey);
            await m.addColumn(welfarePayments, welfarePayments.createdAt);
            await m.addColumn(welfarePayments, welfarePayments.updatedAt);
            await m.addColumn(
              welfareSettings,
              welfareSettings.registrationLinkActive,
            );
          }
          if (from < 3) {
            await m.addColumn(welfarePayments, welfarePayments.note);
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'gmpc_welfare');
  }

  // -------------------------------------------------------------------
  // Reads
  // -------------------------------------------------------------------

  /// Returns the configuration for a year, or null if not yet set up.
  Future<WelfareSetting?> settingForYear(int year) {
    return (select(welfareSettings)..where((row) => row.year.equals(year)))
        .getSingleOrNull();
  }

  /// Inserts or replaces the configuration for a year and queues a push to
  /// Supabase, so the public registration switch and amounts stay in step.
  Future<void> saveSetting(WelfareSettingsCompanion setting) async {
    final year = setting.year.value;
    final existing = await settingForYear(year);
    final configuredAt = setting.configuredAt.present
        ? setting.configuredAt.value
        : (existing?.configuredAt ?? DateTime.now());
    final outbox = _outbox(
      entityType: 'welfare_settings',
      entityId: '$year',
      operation: 'upsert',
      payload: {
        'year': year,
        'monthly_amount': setting.monthlyAmount.present
            ? setting.monthlyAmount.value
            : existing?.monthlyAmount,
        'annual_target': setting.annualTarget.present
            ? setting.annualTarget.value
            : existing?.annualTarget,
        'carry_over_arrears': setting.carryOverUnpaid.present
            ? setting.carryOverUnpaid.value
            : (existing?.carryOverUnpaid ?? false),
        'registration_link_active': setting.registrationLinkActive.present
            ? setting.registrationLinkActive.value
            : (existing?.registrationLinkActive ?? true),
        'configured_at': configuredAt.toIso8601String(),
      },
    );
    await transaction(() async {
      await into(welfareSettings).insertOnConflictUpdate(setting);
      await into(syncOutbox).insert(outbox);
    });
  }

  Future<List<Member>> allMembers() => select(members).get();

  Future<Member?> memberById(String id) =>
      (select(members)..where((row) => row.id.equals(id))).getSingleOrNull();

  Stream<List<Member>> watchMembers() => select(members).watch();

  Future<List<WelfarePayment>> paymentsForYear(int year) =>
      (select(welfarePayments)..where((row) => row.welfareYear.equals(year)))
          .get();

  Stream<List<WelfarePayment>> watchPaymentsForYear(int year) =>
      (select(welfarePayments)
            ..where((row) => row.welfareYear.equals(year))
            ..orderBy([(row) => OrderingTerm.asc(row.month)]))
          .watch();

  Future<List<WelfarePayment>> paymentsForMemberYear(
    String memberId,
    int year,
  ) =>
      (select(welfarePayments)
            ..where(
              (row) =>
                  row.memberId.equals(memberId) &
                  row.welfareYear.equals(year),
            ))
          .get();

  /// Filters by full name, phone, GMPC member code or the "pending" status.
  Future<List<Member>> searchMembers(String query) {
    final pattern = '%${query.trim().toLowerCase()}%';
    return (select(members)
          ..where(
            (row) =>
                row.fullName.lower().like(pattern) |
                row.phone.lower().like(pattern) |
                row.memberCode.lower().like(pattern) |
                row.status.lower().like(pattern),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.fullName)]))
        .get();
  }

  /// FIFO queue used by the sync engine.
  Future<List<SyncOutboxItem>> pendingOutbox() =>
      (select(syncOutbox)
            ..where((row) => row.synced.equals(false))
            ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
          .get();

  Future<int> pendingOutboxCount() async {
    final items = await pendingOutbox();
    return items.length;
  }

  /// Newest local changes first, used by the activity log.
  Future<List<SyncOutboxItem>> recentOutbox({int limit = 40}) =>
      (select(syncOutbox)
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
            ..limit(limit))
          .get();

  // -------------------------------------------------------------------
  // Writes — each remote-bound operation is queued atomically
  // -------------------------------------------------------------------

  SyncOutboxItem _outbox({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> payload,
  }) {
    final now = DateTime.now();
    return SyncOutboxItem(
      id: _uuid.v4(),
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: jsonEncode(payload),
      createdAt: now,
      synced: false,
    );
  }

  /// Saves a new member and its outbox entry in a single Drift transaction.
  Future<void> saveMember({
    required String id,
    required String fullName,
    String? phone,
    String? groupName,
    String? photoPath,
    required DateTime createdAt,
  }) async {
    final member = MembersCompanion.insert(
      id: id,
      fullName: fullName,
      phone: Value(phone),
      groupName: Value(groupName),
      photoPath: Value(photoPath),
      status: const Value('pending'),
      createdAt: createdAt,
      updatedAt: Value(createdAt),
    );
    final outbox = _outbox(
      entityType: 'member',
      entityId: id,
      operation: 'insert',
      payload: {
        'id': id,
        'full_name': fullName,
        'phone': phone,
        'group_name': groupName,
        'status': 'pending',
        'local_photo_path': photoPath,
      },
    );

    await transaction(() async {
      await into(members).insert(member);
      await into(syncOutbox).insert(outbox);
    });
  }

  /// Records one GH₵ payment and its idempotent outbox entry atomically.
  Future<void> recordPayment({
    required String memberId,
    required int year,
    required int month,
    required double amount,
    required String idempotencyKey,
    String? recordedBy,
    String? note,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final payment = WelfarePaymentsCompanion.insert(
      id: id,
      memberId: memberId,
      welfareYear: year,
      month: Value(month),
      amount: Value(amount),
      status: const Value('paid'),
      recordedBy: Value(recordedBy),
      note: Value(note),
      idempotencyKey: Value(idempotencyKey),
      paidAt: now,
      createdAt: Value(now),
      updatedAt: Value(now),
    );
    final outbox = _outbox(
      entityType: 'welfare_payment',
      entityId: id,
      operation: 'insert',
      payload: {
        'id': id,
        'member_id': memberId,
        'year': year,
        'month': month,
        'amount': amount,
        'status': 'paid',
        'void_reason': null,
        'note': note,
        'recorded_by': recordedBy,
        'idempotency_key': idempotencyKey,
      },
    );

    await transaction(() async {
      await into(welfarePayments).insert(payment);
      await into(syncOutbox).insert(outbox);
    });
  }

  /// Voids a payment (never deletes it) and queues the status change.
  Future<void> voidPayment({
    required String paymentId,
    required String reason,
    required String idempotencyKey,
  }) async {
    final now = DateTime.now();
    final outbox = _outbox(
      entityType: 'welfare_payment',
      entityId: paymentId,
      operation: 'void',
      payload: {
        'id': paymentId,
        'status': 'voided',
        'void_reason': reason,
        'idempotency_key': idempotencyKey,
        'updated_at': now.toIso8601String(),
      },
    );

    await transaction(() async {
      await (update(welfarePayments)
            ..where((row) => row.id.equals(paymentId)))
          .write(
        WelfarePaymentsCompanion(
          status: const Value('voided'),
          voidReason: Value(reason),
          updatedAt: Value(now),
          synced: const Value(false),
        ),
      );
      await into(syncOutbox).insert(outbox);
    });
  }

  Future<void> markOutboxSynced(String outboxId) =>
      (update(syncOutbox)..where((row) => row.id.equals(outboxId)))
          .write(const SyncOutboxCompanion(synced: Value(true)));

  /// Applies the server-assigned code and photo path after a successful push.
  Future<void> applySyncedMemberCode(
    String id, {
    required String memberCode,
    String? photoUrl,
    String? status,
  }) =>
      (update(members)..where((row) => row.id.equals(id))).write(
        MembersCompanion(
          memberCode: Value(memberCode),
          photoUrl: Value(photoUrl),
          status: status == null ? const Value.absent() : Value(status),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// Edits a member's details, approval state, code or archive flag and
  /// queues one update row for Supabase.
  Future<void> updateMember({
    required String id,
    String? fullName,
    String? phone,
    String? groupName,
    String? memberCode,
    String? photoPath,
    String? status,
    bool? isActive,
  }) async {
    final current = await (select(members)..where((row) => row.id.equals(id)))
        .getSingleOrNull();
    if (current == null) return;

    final nextName = fullName ?? current.fullName;
    final nextPhone = phone ?? current.phone;
    final nextGroup = groupName ?? current.groupName;
    final nextCode = memberCode ?? current.memberCode;
    final nextPhoto = photoPath ?? current.photoPath;
    final nextStatus = status ?? current.status;
    final nextActive = isActive ?? current.isActive;
    final now = DateTime.now();

    final outbox = _outbox(
      entityType: 'member',
      entityId: id,
      operation: 'update',
      payload: {
        'id': id,
        'full_name': nextName,
        'member_code': nextCode,
        'phone': nextPhone,
        'group_name': nextGroup,
        'status': nextStatus,
        'is_active': nextActive,
        'local_photo_path': nextPhoto,
      },
    );

    await transaction(() async {
      await (update(members)..where((row) => row.id.equals(id))).write(
        MembersCompanion(
          fullName: Value(nextName),
          phone: Value(nextPhone),
          groupName: Value(nextGroup),
          memberCode: Value(nextCode),
          photoPath: Value(nextPhoto),
          status: Value(nextStatus),
          isActive: Value(nextActive),
          updatedAt: Value(now),
        ),
      );
      await into(syncOutbox).insert(outbox);
    });
  }

  /// Approves a member (usually a web registration) and confirms their code.
  Future<void> approveMember(String id, {String? memberCode}) =>
      updateMember(id: id, status: 'active', memberCode: memberCode);

  /// Hides or restores a member who left. Payment history is kept.
  Future<void> setMemberArchived(String id, {required bool archived}) =>
      updateMember(id: id, isActive: !archived);

  Future<void> markPaymentSynced(String id) =>
      (update(welfarePayments)..where((row) => row.id.equals(id)))
          .write(const WelfarePaymentsCompanion(synced: Value(true)));

  // -------------------------------------------------------------------
  // Pull helpers used by SyncService
  // -------------------------------------------------------------------

  Future<void> upsertRemoteMember({
    required String id,
    required String fullName,
    String? memberCode,
    String? phone,
    String? groupName,
    String? photoUrl,
    String? status,
    bool isActive = true,
    required DateTime updatedAt,
  }) {
    return into(members).insertOnConflictUpdate(
      MembersCompanion.insert(
        id: id,
        memberCode: Value(memberCode),
        fullName: fullName,
        phone: Value(phone),
        groupName: Value(groupName),
        photoUrl: Value(photoUrl),
        status: Value(status ?? 'active'),
        isActive: Value(isActive),
        createdAt: updatedAt,
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<void> upsertRemotePayment({
    required String id,
    required String memberId,
    required int year,
    required int month,
    required double amount,
    required String status,
    String? voidReason,
    String? note,
    String? idempotencyKey,
    required DateTime updatedAt,
  }) {
    return into(welfarePayments).insertOnConflictUpdate(
      WelfarePaymentsCompanion.insert(
        id: id,
        memberId: memberId,
        welfareYear: year,
        month: Value(month),
        amount: Value(amount),
        status: Value(status),
        voidReason: Value(voidReason),
        note: Value(note),
        idempotencyKey: Value(idempotencyKey),
        paidAt: updatedAt,
        createdAt: Value(updatedAt),
        updatedAt: Value(updatedAt),
        synced: const Value(true),
      ),
    );
  }
}
