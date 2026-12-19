import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Remembers when the app last completed a successful sync.
class SyncStatusStore {
  const SyncStatusStore();

  static const _lastSyncKey = 'gmpc_last_sync_at';
  static const _storage = FlutterSecureStorage();

  Future<DateTime?> lastSync() async {
    final raw = await _storage.read(key: _lastSyncKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> markSynced([DateTime? when]) =>
      _storage.write(
        key: _lastSyncKey,
        value: (when ?? DateTime.now()).toIso8601String(),
      );
}
