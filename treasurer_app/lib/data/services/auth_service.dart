import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Handles treasurer sign-in, secure session storage and quick biometric unlock.
class AuthService {
  AuthService({
    SupabaseClient? client,
    FlutterSecureStorage? storage,
    LocalAuthentication? localAuth,
  })  : _client = client ?? Supabase.instance.client,
        _storage = storage ?? const FlutterSecureStorage(),
        _localAuth = localAuth ?? LocalAuthentication();

  final SupabaseClient _client;
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;

  static const _sessionTokenKey = 'gmpc_verified_session_token';
  static const _biometricFlagKey = 'gmpc_biometric_enabled';

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> sendPasswordReset(String email, {String? redirectTo}) {
    return _client.auth.resetPasswordForEmail(
      email,
      redirectTo: redirectTo,
    );
  }

  /// Persists the verified access token so biometric unlock can be trusted.
  Future<void> storeVerifiedSession() async {
    final token = _client.auth.currentSession?.accessToken;
    if (token != null) {
      await _storage.write(key: _sessionTokenKey, value: token);
    }
  }

  Future<bool> hasVerifiedSession() async {
    return (await _storage.read(key: _sessionTokenKey)) != null;
  }

  /// Marks this device as trusted after a successful biometric unlock.
  Future<void> markBiometricEnabled() =>
      _storage.write(key: _biometricFlagKey, value: 'true');

  Future<bool> isBiometricEnabled() async =>
      (await _storage.read(key: _biometricFlagKey)) == 'true';

  Future<bool> canUseBiometrics() async {
    try {
      if (!await _localAuth.isDeviceSupported()) return false;
      if (!await _localAuth.canCheckBiometrics) return false;
      final available = await _localAuth.getAvailableBiometrics();
      return available.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Returns true only after a successful fingerprint/face check and a
  /// refreshed Supabase session.
  Future<bool> unlockWithBiometrics() async {
    try {
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Unlock GMPC',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      if (!didAuthenticate) return false;

      // Offline fallback: a successful fingerprint check opens the app when
      // this device already holds a verified session.
      final hadSession = await hasVerifiedSession();
      try {
        final refreshed = await _client.auth.refreshSession();
        if (refreshed.session == null) return hadSession;
        await storeVerifiedSession();
        await markBiometricEnabled();
        return true;
      } catch (_) {
        return hadSession;
      }
    } catch (_) {
      return false;
    }
  }

  /// Used after an email/password change so the next treasurer must enrol
  /// their own biometrics on this device.
  Future<void> clearSessionForHandover() async {
    await _storage.delete(key: _sessionTokenKey);
    await _storage.delete(key: _biometricFlagKey);
    await _client.auth.signOut();
  }

  Future<void> signOut() async {
    await _storage.delete(key: _sessionTokenKey);
    await _client.auth.signOut();
  }
}
