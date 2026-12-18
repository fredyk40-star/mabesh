import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/live_date_service.dart';
import '../dashboard/dashboard_screen.dart';
import '../settings/welfare_setup_screen.dart';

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

  AuthService? _authService;
  bool _busy = false;
  bool _obscurePassword = true;

  AuthService get _auth => _authService ??= AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _database.close();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool get _hasConfig {
    if (AppConstants.hasSupabaseConfig) return true;
    _showMessage('Supabase keys are not configured. Ask your administrator to add --dart-define values.');
    return false;
  }

  /// Uses the device's real date. Never a hardcoded demo date.
  Future<void> _openNextScreen() async {
    final year = _dates.currentYear();
    final setting = await _database.settingForYear(year);
    if (!mounted) return;

    if (setting == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => WelfareSetupScreen(year: year, database: _database),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            year: year,
            setting: setting,
            database: _database,
          ),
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
      await _openNextScreen();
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
      await _auth.sendPasswordReset(email);
      _showMessage('Password reset link sent. Check your email.');
    } catch (_) {
      _showMessage('Could not send the reset link. Try again.');
    }
  }

  Future<void> _unlockWithFingerprint() async {
    if (!_hasConfig) return;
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
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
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
            ),
          ),
        ),
      ),
    );
  }
}
