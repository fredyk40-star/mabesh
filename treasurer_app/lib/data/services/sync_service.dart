import 'dart:convert';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../local/app_database.dart';

/// Result of one push-then-pull cycle, shown on the dashboard.
class SyncResult {
  const SyncResult({
    this.pushed = 0,
    this.failed = 0,
    this.pulledMembers = 0,
    this.pulledPayments = 0,
    this.pulledReconciliations = 0,
    this.errors = const <String>[],
  });

  final int pushed;
  final int failed;
  final int pulledMembers;
  final int pulledPayments;
  final int pulledReconciliations;
  final List<String> errors;

  String get summary =>
      'Synced $pushed item(s), pulled $pulledMembers member(s), '
      '$pulledPayments payment(s), $pulledReconciliations reconciliation(s).';
}

/// FIFO outbox push (with private Storage photo upload) followed by a pull.
class SyncService {
  SyncService({SupabaseClient? client, AppDatabase? database})
    : _database = database ?? AppDatabase(),
      _injectedClient = client;

  static const _photosBucket = 'member-photos';

  final AppDatabase _database;
  final SupabaseClient? _injectedClient;

  SupabaseClient get _supabase => _injectedClient ?? Supabase.instance.client;

  Future<SyncResult> syncNow() async {
    final errors = <String>[];
    var pushed = 0;
    var failed = 0;

    for (final item in await _database.pendingOutbox()) {
      try {
        if (item.entityType == 'member') {
          await _pushMember(item);
        } else if (item.entityType == 'welfare_payment') {
          await _pushPayment(item);
        } else if (item.entityType == 'welfare_settings') {
          await _pushSettings(item);
        } else if (item.entityType == 'welfare_reconciliation') {
          await _pushReconciliation(item);
        }
        pushed++;
      } catch (e) {
        failed++;
        errors.add('${item.entityType}: $e');
      }
    }

    var members = 0;
    var payments = 0;
    var reconciliations = 0;
    try {
      members = await _pullMembers();
      payments = await _pullPayments();
    } catch (e) {
      errors.add('Pull: $e');
    }
    try {
      reconciliations = await _pullReconciliations();
    } catch (e) {
      errors.add('Pull reconciliations: $e');
    }

    return SyncResult(
      pushed: pushed,
      failed: failed,
      pulledMembers: members,
      pulledPayments: payments,
      pulledReconciliations: reconciliations,
      errors: errors,
    );
  }

  /// Downloads one year's settings without pushing local defaults first.
  Future<bool> pullWelfareSetting(int year) async {
    final row = await _supabase
        .from('welfare_settings')
        .select()
        .eq('year', year)
        .maybeSingle();
    if (row == null) return false;

    return _database.upsertRemoteSetting(
      year: (row['year'] as num).toInt(),
      monthlyAmount: (row['monthly_amount'] as num).toDouble(),
      annualTarget: (row['annual_target'] as num).toDouble(),
      carryOverUnpaid: (row['carry_over_arrears'] as bool?) ?? false,
      registrationLinkActive:
          (row['registration_link_active'] as bool?) ?? true,
      configuredAt: _readDate(row['configured_at']),
    );
  }

  // -------------------------------------------------------------------
  // Push
  // -------------------------------------------------------------------

  Future<void> _pushMember(SyncOutboxItem item) async {
    final payload = jsonDecode(item.payload) as Map<String, dynamic>;
    final id = payload['id'] as String;
    String? photoPath;

    final localPath = payload['local_photo_path'] as String?;
    if (localPath != null && File(localPath).existsSync()) {
      photoPath = '$id.jpg';
      final bytes = await File(localPath).readAsBytes();
      await _supabase.storage
          .from(_photosBucket)
          .uploadBinary(
            photoPath,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );
    }

    final row = <String, dynamic>{
      'id': id,
      'full_name': payload['full_name'],
      'phone': payload['phone'],
      'group_name': payload['group_name'],
      'status': payload['status'] ?? 'pending',
    };
    const detailKeys = [
      'email',
      'gender',
      'date_of_birth',
      'residential_address',
      'emergency_contact_name',
      'emergency_contact_phone',
      'membership_start_date',
      'occupation',
      'marital_status',
      'next_of_kin_name',
      'next_of_kin_phone',
      'national_id',
      'consent_given',
      'consent_at',
      'membership_type',
      'treasurer_notes',
    ];
    for (final key in detailKeys) {
      if (payload.containsKey(key)) {
        row[key] = payload[key];
      }
    }
    if (payload['is_active'] is bool) {
      row['is_active'] = payload['is_active'];
    }
    // A code typed by the treasurer overrides the server default.
    final typedCode = payload['member_code'] as String?;
    if (item.operation == 'update' &&
        typedCode != null &&
        typedCode.isNotEmpty) {
      row['member_code'] = typedCode;
    }
    if (photoPath != null) row['photo_url'] = photoPath;

    final saved = await _supabase
        .from('members')
        .upsert(row, onConflict: 'id')
        .select()
        .single();

    await _database.applySyncedMemberCode(
      id,
      memberCode: (saved['member_code'] as String?) ?? typedCode ?? '',
      photoUrl: (saved['photo_url'] as String?) ?? photoPath,
    );
    await _database.markOutboxSynced(item.id);
  }

  /// Pushes year settings, including the public registration on/off switch.
  Future<void> _pushSettings(SyncOutboxItem item) async {
    final payload = jsonDecode(item.payload) as Map<String, dynamic>;
    await _supabase.from('welfare_settings').upsert({
      'year': payload['year'],
      'monthly_amount': payload['monthly_amount'],
      'annual_target': payload['annual_target'],
      'carry_over_arrears': payload['carry_over_arrears'],
      'registration_link_active': payload['registration_link_active'],
      'configured_at': payload['configured_at'],
    }, onConflict: 'year');
    await _database.markOutboxSynced(item.id);
  }

  Future<void> _pushReconciliation(SyncOutboxItem item) async {
    final payload = jsonDecode(item.payload) as Map<String, dynamic>;
    await _supabase.from('welfare_reconciliations').upsert({
      'year': payload['year'],
      'month': payload['month'],
      'recorded_total': payload['recorded_total'],
      'counted_cash': payload['counted_cash'],
      'counted_momo': payload['counted_momo'],
      'counted_other': payload['counted_other'],
      'counted_total': payload['counted_total'],
      'difference': payload['difference'],
      'note': payload['note'],
      'status': payload['status'],
      'reconciled_by': payload['reconciled_by'],
      'reconciled_at': payload['reconciled_at'],
      'created_at': payload['created_at'],
      'updated_at': payload['updated_at'],
    }, onConflict: 'year,month');
    await _database.markOutboxSynced(item.id);
  }

  Future<void> _pushPayment(SyncOutboxItem item) async {
    final payload = jsonDecode(item.payload) as Map<String, dynamic>;
    final operation = item.operation;

    final row = <String, dynamic>{
      'id': payload['id'],
      'idempotency_key': payload['idempotency_key'],
    };
    if (operation == 'void') {
      row['status'] = 'voided';
      row['void_reason'] = payload['void_reason'];
    } else {
      row.addAll({
        'member_id': payload['member_id'],
        'year': payload['year'],
        'month': payload['month'],
        'amount': payload['amount'],
        'status': 'paid',
        'note': payload['note'],
        'recorded_by': payload['recorded_by'],
      });
    }

    await _supabase
        .from('welfare_payments')
        .upsert(row, onConflict: 'id')
        .select();

    if (operation != 'void') {
      await _database.markPaymentSynced(payload['id'] as String);
    }
    await _database.markOutboxSynced(item.id);
  }

  // -------------------------------------------------------------------
  // Pull — locally pending rows are never overwritten
  // -------------------------------------------------------------------

  Future<int> _pullMembers() async {
    final pendingIds = (await _database.pendingOutbox())
        .where((item) => item.entityType == 'member')
        .map((item) => item.entityId)
        .toSet();

    final rows = await _supabase.from('members').select();
    var pulled = 0;
    for (final row in rows) {
      final id = row['id'] as String;
      if (pendingIds.contains(id)) continue;
      await _database.upsertRemoteMember(
        id: id,
        memberCode: row['member_code'] as String?,
        fullName: row['full_name'] as String,
        phone: row['phone'] as String?,
        groupName: row['group_name'] as String?,
        email: row['email'] as String?,
        gender: row['gender'] as String?,
        dateOfBirth: _readDateOrNull(row['date_of_birth']),
        residentialAddress: row['residential_address'] as String?,
        emergencyContactName: row['emergency_contact_name'] as String?,
        emergencyContactPhone: row['emergency_contact_phone'] as String?,
        membershipStartDate: _readDateOrNull(row['membership_start_date']),
        occupation: row['occupation'] as String?,
        maritalStatus: row['marital_status'] as String?,
        nextOfKinName: row['next_of_kin_name'] as String?,
        nextOfKinPhone: row['next_of_kin_phone'] as String?,
        nationalId: row['national_id'] as String?,
        consentGiven: (row['consent_given'] as bool?) ?? false,
        consentAt: _readDateOrNull(row['consent_at']),
        membershipType: (row['membership_type'] as String?) ?? 'member',
        treasurerNotes: row['treasurer_notes'] as String?,
        photoUrl: row['photo_url'] as String?,
        status: row['status'] as String?,
        isActive: (row['is_active'] as bool?) ?? true,
        updatedAt: _readDate(row['updated_at']),
      );
      pulled++;
    }
    return pulled;
  }

  Future<int> _pullPayments() async {
    final pendingIds = (await _database.pendingOutbox())
        .where((item) => item.entityType == 'welfare_payment')
        .map((item) => item.entityId)
        .toSet();

    final rows = await _supabase.from('welfare_payments').select();
    var pulled = 0;
    for (final row in rows) {
      final id = row['id'] as String;
      if (pendingIds.contains(id)) continue;
      await _database.upsertRemotePayment(
        id: id,
        memberId: row['member_id'] as String,
        year: (row['year'] as num).toInt(),
        month: (row['month'] as num).toInt(),
        amount: (row['amount'] as num).toDouble(),
        status: row['status'] as String,
        voidReason: row['void_reason'] as String?,
        note: row['note'] as String?,
        idempotencyKey: row['idempotency_key'] as String?,
        updatedAt: _readDate(row['updated_at']),
      );
      pulled++;
    }
    return pulled;
  }

  Future<int> _pullReconciliations() async {
    final pendingIds = (await _database.pendingOutbox())
        .where((item) => item.entityType == 'welfare_reconciliation')
        .map((item) => item.entityId)
        .toSet();

    final rows = await _supabase.from('welfare_reconciliations').select();
    var pulled = 0;
    for (final row in rows) {
      final year = (row['year'] as num).toInt();
      final month = (row['month'] as num).toInt();
      if (pendingIds.contains('$year-$month')) continue;
      await _database.upsertRemoteReconciliation(
        year: year,
        month: month,
        recordedTotal: (row['recorded_total'] as num?)?.toDouble() ?? 0,
        countedCash: (row['counted_cash'] as num?)?.toDouble() ?? 0,
        countedMomo: (row['counted_momo'] as num?)?.toDouble() ?? 0,
        countedOther: (row['counted_other'] as num?)?.toDouble() ?? 0,
        countedTotal: (row['counted_total'] as num?)?.toDouble() ?? 0,
        difference: (row['difference'] as num?)?.toDouble() ?? 0,
        note: row['note'] as String?,
        status: (row['status'] as String?) ?? 'reconciled',
        reconciledBy: row['reconciled_by'] as String?,
        reconciledAt: _readDateOrNull(row['reconciled_at']),
        createdAt: _readDate(row['created_at']),
        updatedAt: _readDate(row['updated_at']),
      );
      pulled++;
    }
    return pulled;
  }

  DateTime _readDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  DateTime? _readDateOrNull(dynamic value) {
    if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
    return null;
  }

  /// Signed URL for a private bucket photo (valid for 7 days).
  Future<String?> photoUrl(String? path) async {
    if (path == null || path.isEmpty) return null;
    try {
      return await _supabase.storage
          .from(_photosBucket)
          .createSignedUrl(path, 60 * 60 * 24 * 7);
    } catch (_) {
      return null;
    }
  }
}
