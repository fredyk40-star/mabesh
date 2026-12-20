import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/member_validation.dart';

part 'app_database.g.dart';

/// Member records cached locally for offline-first access.
///
/// `status` stays `pending` until the sync engine receives the server-assigned
/// `member_code` (for example GMPC-12345678). Until then the UI shows a
/// "Pending ID" badge.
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
  TextColumn get status => text().withDefault(const Constant('pending'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get gender => text().nullable()();
  DateTimeColumn get dateOfBirth => dateTime().nullable()();
  TextColumn get residentialAddress => text().nullable()();
  TextColumn get emergencyContactName => text().nullable()();
  TextColumn get emergencyContactPhone => text().nullable()();
  DateTimeColumn get membershipStartDate => dateTime().nullable()();
  TextColumn get occupation => text().nullable()();
  TextColumn get maritalStatus => text().nullable()();
  TextColumn get nextOfKinName => text().nullable()();
  TextColumn get nextOfKinPhone => text().nullable()();
  TextColumn get nationalId => text().nullable()();
  BoolColumn get consentGiven => boolean().withDefault(const Constant(false))();
  DateTimeColumn get consentAt => dateTime().nullable()();
  TextColumn get membershipType =>
      text().withDefault(const Constant('member'))();
  TextColumn get treasurerNotes => text().nullable()();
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

/// Monthly cash/MoMo reconciliation against recorded welfare payments.
@DataClassName('WelfareReconciliation')
class WelfareReconciliations extends Table {
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  RealColumn get recordedTotal => real().withDefault(const Constant(0))();
  RealColumn get countedCash => real().withDefault(const Constant(0))();
  RealColumn get countedMomo => real().withDefault(const Constant(0))();
  RealColumn get countedOther => real().withDefault(const Constant(0))();
  RealColumn get countedTotal => real().withDefault(const Constant(0))();
  RealColumn get difference => real().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('reconciled'))();
  TextColumn get reconciledBy => text().nullable()();
  DateTimeColumn get reconciledAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {year, month};
}

/// Local SQLite database for the treasurer app.
@DriftDatabase(
  tables: [
    Members,
    WelfarePayments,
    WelfareSettings,
    SyncOutbox,
    WelfareReconciliations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  static final _uuid = const Uuid();

  @override
  int get schemaVersion => 5;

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
      if (from < 4) {
        await m.addColumn(members, members.gender);
        await m.addColumn(members, members.dateOfBirth);
        await m.addColumn(members, members.residentialAddress);
        await m.addColumn(members, members.emergencyContactName);
        await m.addColumn(members, members.emergencyContactPhone);
        await m.addColumn(members, members.membershipStartDate);
        await m.addColumn(members, members.occupation);
        await m.addColumn(members, members.maritalStatus);
        await m.addColumn(members, members.nextOfKinName);
        await m.addColumn(members, members.nextOfKinPhone);
        await m.addColumn(members, members.nationalId);
        await m.addColumn(members, members.consentGiven);
        await m.addColumn(members, members.consentAt);
        await m.addColumn(members, members.membershipType);
        await m.addColumn(members, members.treasurerNotes);
      }
      if (from < 5) {
        await m.createTable(welfareReconciliations);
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
    return (select(
      welfareSettings,
    )..where((row) => row.year.equals(year))).getSingleOrNull();
  }

  /// Stores a server setting without queuing it to be pushed back.
  ///
  /// A pending local edit takes precedence until it has synced.
  Future<bool> upsertRemoteSetting({
    required int year,
    required double monthlyAmount,
    required double annualTarget,
    required bool carryOverUnpaid,
    required bool registrationLinkActive,
    required DateTime configuredAt,
  }) async {
    final pendingEdits =
        await (select(syncOutbox)..where(
              (row) =>
                  row.entityType.equals('welfare_settings') &
                  row.entityId.equals('$year') &
                  row.synced.equals(false),
            ))
            .get();
    if (pendingEdits.isNotEmpty) return false;

    await into(welfareSettings).insertOnConflictUpdate(
      WelfareSettingsCompanion.insert(
        year: Value(year),
        monthlyAmount: monthlyAmount,
        annualTarget: annualTarget,
        carryOverUnpaid: Value(carryOverUnpaid),
        registrationLinkActive: Value(registrationLinkActive),
        configuredAt: configuredAt,
      ),
    );
    return true;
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

  Future<List<WelfarePayment>> paymentsForYear(int year) => (select(
    welfarePayments,
  )..where((row) => row.welfareYear.equals(year))).get();

  Stream<List<WelfarePayment>> watchPaymentsForYear(int year) =>
      (select(welfarePayments)
            ..where((row) => row.welfareYear.equals(year))
            ..orderBy([(row) => OrderingTerm.asc(row.month)]))
          .watch();

  Future<List<WelfarePayment>> paymentsForMemberYear(
    String memberId,
    int year,
  ) =>
      (select(welfarePayments)..where(
            (row) =>
                row.memberId.equals(memberId) & row.welfareYear.equals(year),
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

  /// Active members matching the same phone (canonical Ghana format) or the
  /// same full name (case/whitespace-insensitive). Used for duplicate warnings.
  Future<List<Member>> findDuplicateMembers({
    String? fullName,
    String? phone,
    String? excludeId,
  }) async {
    final members = await allMembers();
    final phoneKey = normalizeGhanaPhone(phone);
    final nameKey = (fullName ?? '').trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    return members.where((member) {
      if (!member.isActive || member.id == excludeId) return false;
      final otherPhone = normalizeGhanaPhone(member.phone);
      final otherName = member.fullName.trim().toLowerCase().replaceAll(
        RegExp(r'\s+'),
        ' ',
      );
      return (phoneKey.isNotEmpty && otherPhone == phoneKey) ||
          (nameKey.isNotEmpty && otherName == nameKey);
    }).toList();
  }

  /// Saves a new member and its outbox entry in a single Drift transaction.
  Future<void> saveMember({
    required String id,
    required String fullName,
    String? phone,
    String? groupName,
    String? email,
    String? gender,
    DateTime? dateOfBirth,
    String? residentialAddress,
    String? emergencyContactName,
    String? emergencyContactPhone,
    DateTime? membershipStartDate,
    String? occupation,
    String? maritalStatus,
    String? nextOfKinName,
    String? nextOfKinPhone,
    String? nationalId,
    bool consentGiven = false,
    String membershipType = 'member',
    String? treasurerNotes,
    String? photoPath,
    required DateTime createdAt,
  }) async {
    final consentAt = consentGiven ? createdAt : null;
    final member = MembersCompanion.insert(
      id: id,
      fullName: fullName,
      phone: Value(phone),
      groupName: Value(groupName),
      email: Value(email),
      gender: Value(gender),
      dateOfBirth: Value(dateOfBirth),
      residentialAddress: Value(residentialAddress),
      emergencyContactName: Value(emergencyContactName),
      emergencyContactPhone: Value(emergencyContactPhone),
      membershipStartDate: Value(membershipStartDate),
      occupation: Value(occupation),
      maritalStatus: Value(maritalStatus),
      nextOfKinName: Value(nextOfKinName),
      nextOfKinPhone: Value(nextOfKinPhone),
      nationalId: Value(nationalId),
      consentGiven: Value(consentGiven),
      consentAt: Value(consentAt),
      membershipType: Value(membershipType),
      treasurerNotes: Value(treasurerNotes),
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
        'email': email,
        'gender': gender,
        'date_of_birth': dateOfBirth == null ? null : dateOnlyIso(dateOfBirth),
        'residential_address': residentialAddress,
        'emergency_contact_name': emergencyContactName,
        'emergency_contact_phone': emergencyContactPhone,
        'membership_start_date': membershipStartDate == null
            ? null
            : dateOnlyIso(membershipStartDate),
        'occupation': occupation,
        'marital_status': maritalStatus,
        'next_of_kin_name': nextOfKinName,
        'next_of_kin_phone': nextOfKinPhone,
        'national_id': nationalId,
        'consent_given': consentGiven,
        'consent_at': consentAt?.toIso8601String(),
        'membership_type': membershipType,
        'treasurer_notes': treasurerNotes,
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
    final member = await (select(
      members,
    )..where((row) => row.id.equals(memberId))).getSingleOrNull();
    if (member == null || !member.isActive || member.status != 'active') {
      throw StateError('Approve this member before recording payments.');
    }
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
      await (update(
        welfarePayments,
      )..where((row) => row.id.equals(paymentId))).write(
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
      (update(syncOutbox)..where((row) => row.id.equals(outboxId))).write(
        const SyncOutboxCompanion(synced: Value(true)),
      );

  /// Applies the server-assigned code and photo path after a successful push.
  Future<void> applySyncedMemberCode(
    String id, {
    required String memberCode,
    String? photoUrl,
    String? status,
  }) => (update(members)..where((row) => row.id.equals(id))).write(
    MembersCompanion(
      memberCode: Value(memberCode),
      photoUrl: Value(photoUrl),
      status: status == null ? const Value.absent() : Value(status),
      updatedAt: Value(DateTime.now()),
    ),
  );

  /// Edits a member's details, approval state, code or archive flag and
  /// queues one update row for Supabase.
  ///
  /// Pass [replaceDetails] = true when saving the full edit form so cleared
  /// optional fields are set to null instead of keeping the old value.
  Future<void> updateMember({
    required String id,
    String? fullName,
    String? phone,
    String? groupName,
    String? email,
    String? gender,
    DateTime? dateOfBirth,
    String? residentialAddress,
    String? emergencyContactName,
    String? emergencyContactPhone,
    DateTime? membershipStartDate,
    String? occupation,
    String? maritalStatus,
    String? nextOfKinName,
    String? nextOfKinPhone,
    String? nationalId,
    bool? consentGiven,
    String? membershipType,
    String? treasurerNotes,
    bool replaceDetails = false,
    String? memberCode,
    String? photoPath,
    String? status,
    bool? isActive,
  }) async {
    final current = await (select(
      members,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (current == null) return;

    final nextName = fullName ?? current.fullName;
    final nextPhone = replaceDetails ? phone : (phone ?? current.phone);
    final nextGroup = replaceDetails
        ? groupName
        : (groupName ?? current.groupName);
    final nextEmail = replaceDetails ? email : (email ?? current.email);
    final nextGender = replaceDetails ? gender : (gender ?? current.gender);
    final nextDob = replaceDetails
        ? dateOfBirth
        : (dateOfBirth ?? current.dateOfBirth);
    final nextAddress = replaceDetails
        ? residentialAddress
        : (residentialAddress ?? current.residentialAddress);
    final nextEmergencyName = replaceDetails
        ? emergencyContactName
        : (emergencyContactName ?? current.emergencyContactName);
    final nextEmergencyPhone = replaceDetails
        ? emergencyContactPhone
        : (emergencyContactPhone ?? current.emergencyContactPhone);
    final nextStartDate = replaceDetails
        ? membershipStartDate
        : (membershipStartDate ?? current.membershipStartDate);
    final nextOccupation = replaceDetails
        ? occupation
        : (occupation ?? current.occupation);
    final nextMarital = replaceDetails
        ? maritalStatus
        : (maritalStatus ?? current.maritalStatus);
    final nextNextOfKinName = replaceDetails
        ? nextOfKinName
        : (nextOfKinName ?? current.nextOfKinName);
    final nextNextOfKinPhone = replaceDetails
        ? nextOfKinPhone
        : (nextOfKinPhone ?? current.nextOfKinPhone);
    final nextNationalId = replaceDetails
        ? nationalId
        : (nationalId ?? current.nationalId);
    final nextConsent = consentGiven ?? current.consentGiven;
    final nextConsentAt = nextConsent
        ? (consentGiven == true
              ? (current.consentAt ?? DateTime.now())
              : current.consentAt)
        : null;
    final nextMembershipType = replaceDetails
        ? (membershipType ?? current.membershipType)
        : (membershipType ?? current.membershipType);
    final nextNotes = replaceDetails
        ? treasurerNotes
        : (treasurerNotes ?? current.treasurerNotes);
    final nextCode = memberCode ?? current.memberCode;
    final nextPhoto = replaceDetails
        ? photoPath
        : (photoPath ?? current.photoPath);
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
        'email': nextEmail,
        'gender': nextGender,
        'date_of_birth': nextDob == null ? null : dateOnlyIso(nextDob),
        'residential_address': nextAddress,
        'emergency_contact_name': nextEmergencyName,
        'emergency_contact_phone': nextEmergencyPhone,
        'membership_start_date': nextStartDate == null
            ? null
            : dateOnlyIso(nextStartDate),
        'occupation': nextOccupation,
        'marital_status': nextMarital,
        'next_of_kin_name': nextNextOfKinName,
        'next_of_kin_phone': nextNextOfKinPhone,
        'national_id': nextNationalId,
        'consent_given': nextConsent,
        'consent_at': nextConsentAt?.toIso8601String(),
        'membership_type': nextMembershipType,
        'treasurer_notes': nextNotes,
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
          email: Value(nextEmail),
          gender: Value(nextGender),
          dateOfBirth: Value(nextDob),
          residentialAddress: Value(nextAddress),
          emergencyContactName: Value(nextEmergencyName),
          emergencyContactPhone: Value(nextEmergencyPhone),
          membershipStartDate: Value(nextStartDate),
          occupation: Value(nextOccupation),
          maritalStatus: Value(nextMarital),
          nextOfKinName: Value(nextNextOfKinName),
          nextOfKinPhone: Value(nextNextOfKinPhone),
          nationalId: Value(nextNationalId),
          consentGiven: Value(nextConsent),
          consentAt: Value(nextConsentAt),
          membershipType: Value(nextMembershipType),
          treasurerNotes: Value(nextNotes),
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
      (update(welfarePayments)..where((row) => row.id.equals(id))).write(
        const WelfarePaymentsCompanion(synced: Value(true)),
      );

  // -------------------------------------------------------------------
  // Pull helpers used by SyncService
  // -------------------------------------------------------------------

  Future<void> upsertRemoteMember({
    required String id,
    required String fullName,
    String? memberCode,
    String? phone,
    String? groupName,
    String? email,
    String? gender,
    DateTime? dateOfBirth,
    String? residentialAddress,
    String? emergencyContactName,
    String? emergencyContactPhone,
    DateTime? membershipStartDate,
    String? occupation,
    String? maritalStatus,
    String? nextOfKinName,
    String? nextOfKinPhone,
    String? nationalId,
    bool consentGiven = false,
    DateTime? consentAt,
    String membershipType = 'member',
    String? treasurerNotes,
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
        email: Value(email),
        gender: Value(gender),
        dateOfBirth: Value(dateOfBirth),
        residentialAddress: Value(residentialAddress),
        emergencyContactName: Value(emergencyContactName),
        emergencyContactPhone: Value(emergencyContactPhone),
        membershipStartDate: Value(membershipStartDate),
        occupation: Value(occupation),
        maritalStatus: Value(maritalStatus),
        nextOfKinName: Value(nextOfKinName),
        nextOfKinPhone: Value(nextOfKinPhone),
        nationalId: Value(nationalId),
        consentGiven: Value(consentGiven),
        consentAt: Value(consentAt),
        membershipType: Value(membershipType),
        treasurerNotes: Value(treasurerNotes),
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

  // -------------------------------------------------------------------
  // Reconciliation
  // -------------------------------------------------------------------

  Future<WelfareReconciliation?> reconciliationForMonth(int year, int month) {
    return (select(welfareReconciliations)
          ..where((r) => r.year.equals(year) & r.month.equals(month)))
        .getSingleOrNull();
  }

  Future<List<WelfareReconciliation>> reconciliationsForYear(int year) {
    return (select(welfareReconciliations)
          ..where((r) => r.year.equals(year))
          ..orderBy([(r) => OrderingTerm.desc(r.month)]))
        .get();
  }

  Future<void> saveReconciliation({
    required int year,
    required int month,
    required double recordedTotal,
    required double countedCash,
    required double countedMomo,
    required double countedOther,
    String? note,
    String? reconciledBy,
    String status = 'reconciled',
  }) async {
    final now = DateTime.now();
    final existing = await reconciliationForMonth(year, month);
    final countedTotal = countedCash + countedMomo + countedOther;
    final difference = countedTotal - recordedTotal;
    final createdAt = existing?.createdAt ?? now;
    final reconciledAt = status == 'reconciled' ? now : existing?.reconciledAt;
    final row = WelfareReconciliationsCompanion.insert(
      year: year,
      month: month,
      recordedTotal: Value(recordedTotal),
      countedCash: Value(countedCash),
      countedMomo: Value(countedMomo),
      countedOther: Value(countedOther),
      countedTotal: Value(countedTotal),
      difference: Value(difference),
      note: Value(note),
      status: Value(status),
      reconciledBy: Value(reconciledBy),
      reconciledAt: Value(reconciledAt),
      createdAt: createdAt,
      updatedAt: now,
    );
    final outbox = _outbox(
      entityType: 'welfare_reconciliation',
      entityId: '$year-$month',
      operation: 'upsert',
      payload: {
        'year': year,
        'month': month,
        'recorded_total': recordedTotal,
        'counted_cash': countedCash,
        'counted_momo': countedMomo,
        'counted_other': countedOther,
        'counted_total': countedTotal,
        'difference': difference,
        'note': note,
        'status': status,
        'reconciled_by': reconciledBy,
        'reconciled_at': reconciledAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
        'updated_at': now.toIso8601String(),
      },
    );
    await transaction(() async {
      await into(welfareReconciliations).insertOnConflictUpdate(row);
      await into(syncOutbox).insert(outbox);
    });
  }

  Future<bool> upsertRemoteReconciliation({
    required int year,
    required int month,
    required double recordedTotal,
    required double countedCash,
    required double countedMomo,
    required double countedOther,
    required double countedTotal,
    required double difference,
    String? note,
    required String status,
    String? reconciledBy,
    DateTime? reconciledAt,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) async {
    final pending = await (select(syncOutbox)..where(
          (row) =>
              row.entityType.equals('welfare_reconciliation') &
              row.entityId.equals('$year-$month') &
              row.synced.equals(false),
        )).get();
    if (pending.isNotEmpty) return false;
    await into(welfareReconciliations).insertOnConflictUpdate(
      WelfareReconciliationsCompanion.insert(
        year: year,
        month: month,
        recordedTotal: Value(recordedTotal),
        countedCash: Value(countedCash),
        countedMomo: Value(countedMomo),
        countedOther: Value(countedOther),
        countedTotal: Value(countedTotal),
        difference: Value(difference),
        note: Value(note),
        status: Value(status),
        reconciledBy: Value(reconciledBy),
        reconciledAt: Value(reconciledAt),
        createdAt: createdAt,
        updatedAt: updatedAt,
      ),
    );
    return true;
  }
}
