import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/local_pin_service.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/sync_service.dart';
import '../settings/welfare_setup_screen.dart';
import '../shell/home_shell.dart';

/// Treasurer sign-in. No account picker, no public registration.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _database = AppDatabase();
  final _dates = const LiveDateService();
  final _pinService = LocalPinService();

  AuthService? _authService;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _hasPin = false;
  bool _canUseBiometrics = false;

  AuthService get _auth => _authService ??= AuthService();

  @override
  void initState() {
    super.initState();
    _pinService.hasPin().then((value) {
      if (mounted) setState(() => _hasPin = value);
    });
    _auth.canUseBiometrics().then((value) {
      if (mounted) setState(() => _canUseBiometrics = value);
    });
  }

  /// Opens the app with the local PIN. Works without internet.
  Future<void> _unlockWithPin() async {
    final pin = await showDialog<String>(
      context: context,
      builder: (_) => const _PinEntryDialog(),
    );
    if (pin == null || pin.isEmpty) return;
    final ok = await _pinService.verifyPin(pin);
    if (!ok) {
      if (mounted) _showMessage('Wrong PIN. Try again.');
      return;
    }
    await _openNextScreen();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    // The database is passed to the setup and dashboard screens, so keep it
    // open for the whole session.
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool get _hasConfig {
    if (AppConstants.hasSupabaseConfig) return true;
    _showMessage(
      'Supabase keys are not configured. Ask your administrator to add --dart-define values.',
    );
    return false;
  }

  /// Uses the device's real date. Never a hardcoded demo date.
  Future<void> _openNextScreen({bool refreshRemoteSettings = false}) async {
    final year = _dates.currentYear();
    var settingsRefreshFailed = false;
    if (refreshRemoteSettings) {
      try {
        await SyncService(database: _database).pullWelfareSetting(year);
      } catch (_) {
        settingsRefreshFailed = true;
      }
    }

    final setting = await _database.settingForYear(year);
    if (!mounted) return;

    if (setting == null) {
      if (settingsRefreshFailed) {
        _showMessage(
          'Could not load saved welfare settings. Check your connection and try signing in again.',
        );
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => WelfareSetupScreen(year: year, database: _database),
        ),
      );
    } else {
      if (settingsRefreshFailed) {
        _showMessage(
          'Could not refresh welfare settings. Using this device\'s saved settings.',
        );
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => HomeShell(year: year, database: _database),
        ),
      );
    }
  }

  Future<void> _signIn() async {
    if (!_hasConfig) return;
    setState(() => _busy = true);
    try {
      final response = await _auth.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (response.session == null) {
        _showMessage('Sign in failed. Check your email and password.');
        return;
      }
      await _auth.storeVerifiedSession();
      await _openNextScreen(refreshRemoteSettings: true);
    } catch (_) {
      _showMessage('Sign in failed. Check your email and password.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    if (!_hasConfig) return;
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showMessage('Enter your email first.');
      return;
    }
    try {
      await _auth.sendPasswordReset(
        email,
        redirectTo: AppConstants.passwordResetRedirectUrl,
      );
      _showMessage('Password reset link sent. Check your email.');
    } catch (_) {
      _showMessage('Could not send the reset link. Try again.');
    }
  }

  Future<void> _unlockWithFingerprint() async {
    if (!_hasConfig || !_canUseBiometrics) return;
    setState(() => _busy = true);
    try {
      final unlocked = await _auth.unlockWithBiometrics();
      if (!unlocked) {
        _showMessage('Fingerprint unlock was not completed.');
        return;
      }
      await _openNextScreen();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GmpcColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(GmpcSizes.pagePadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(AppConstants.logoAsset, height: 120),
                const SizedBox(height: 24),
                Text(
                  AppConstants.orgName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.systemName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: GmpcColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: GmpcSizes.gap),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _forgotPassword,
                    child: const Text('Forgot Password?'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: GmpcSizes.minTapHeight,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _signIn,
                    child: const Text('Sign In →'),
                  ),
                ),
                if (_hasPin) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: GmpcSizes.minTapHeight,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _unlockWithPin,
                      icon: const Icon(Icons.pin_outlined),
                      label: const Text('Unlock with PIN'),
                    ),
                  ),
                ],
                if (_canUseBiometrics) ...[
                  const SizedBox(height: GmpcSizes.gap),
                  SizedBox(
                    height: GmpcSizes.minTapHeight,
                    child: ElevatedButton.icon(
                      onPressed: _busy ? null : _unlockWithFingerprint,
                      icon: const Icon(Icons.fingerprint, size: 26),
                      label: const Text('Unlock with Fingerprint'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: GmpcColors.accent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinEntryDialog extends StatefulWidget {
  const _PinEntryDialog();

  @override
  State<_PinEntryDialog> createState() => _PinEntryDialogState();
}

class _PinEntryDialogState extends State<_PinEntryDialog> {
  final _controller = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Unlock with PIN'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        obscureText: _obscure,
        keyboardType: TextInputType.number,
        maxLength: 6,
        decoration: InputDecoration(
          labelText: 'Offline PIN',
          counterText: '',
          suffixIcon: IconButton(
            icon: Icon(
              _obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
        onSubmitted: (value) {
          if (value.trim().length >= 4) Navigator.pop(context, value.trim());
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final pin = _controller.text.trim();
            if (pin.length < 4) return;
            Navigator.pop(context, pin);
          },
          child: const Text('Unlock'),
        ),
      ],
    );
  }
}
