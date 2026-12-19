import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/local_pin_service.dart';
import '../auth/login_screen.dart';

/// Treasurer account security: change email (verification flow) or password.
/// Either change clears the local session and biometric flag so the next
/// treasurer enrols fresh biometrics on handover.
class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _pinService = LocalPinService();

  AuthService? _auth;
  bool _busy = false;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _pinService.hasPin().then((value) {
      if (mounted) setState(() => _hasPin = value);
    });
  }

  AuthService get _authService => _auth ??= AuthService();
  SupabaseClient get _client => Supabase.instance.client;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool get _hasConfig {
    if (AppConstants.hasSupabaseConfig) return true;
    _showMessage('Supabase keys are not configured.');
    return false;
  }

  Future<void> _finishHandover(String message) async {
    await _pinService.clearPin();
    await _authService.clearSessionForHandover();
    if (!mounted) return;
    _showMessage(message);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _changeEmail() async {
    if (!_hasConfig) return;
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      _showMessage('Enter a valid new email address.');
      return;
    }

    setState(() => _busy = true);
    try {
      await _client.auth.updateUser(UserAttributes(email: email));
      await _finishHandover('Verification sent to $email. Confirm it to finish.');
    } catch (e) {
      _showMessage('Could not request the email change: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changePassword() async {
    if (!_hasConfig) return;
    final password = _passwordController.text;
    if (password.length < 6) {
      _showMessage('Use a password of at least 6 characters.');
      return;
    }
    if (password != _confirmController.text) {
      _showMessage('Passwords do not match.');
      return;
    }

    setState(() => _busy = true);
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
      await _finishHandover('Password changed. Please sign in again.');
    } catch (e) {
      _showMessage('Could not change the password: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _managePin() async {
    final changing = _hasPin;
    final entry = await showDialog<_PinSetupResult>(
      context: context,
      builder: (_) => _PinSetupDialog(changing: changing),
    );
    if (entry == null) return;
    if (changing) {
      final ok = await _pinService.verifyPin(entry.current ?? '');
      if (!ok) {
        if (mounted) _showMessage('Current PIN is wrong.');
        return;
      }
    }
    await _pinService.setPin(entry.newPin);
    if (mounted) {
      setState(() => _hasPin = true);
      _showMessage('Offline PIN saved. You can now unlock without internet.');
    }
  }

  Future<void> _removePin() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove offline PIN?'),
        content: const Text('You will need internet to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _pinService.clearPin();
    if (mounted) {
      setState(() => _hasPin = false);
      _showMessage('Offline PIN removed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentEmail = AppConstants.hasSupabaseConfig
        ? _client.auth.currentUser?.email ?? 'Unknown'
        : 'Not configured';

    return Scaffold(
      backgroundColor: GmpcColors.background,
      appBar: AppBar(
        title: const Text('Account Security'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(GmpcSizes.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Signed in as',
                style: const TextStyle(
                  fontSize: 16,
                  color: GmpcColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(currentEmail, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 32),
              const Text('Change Email', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'New Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _changeEmail,
                  icon: const Icon(Icons.mark_email_unread_outlined),
                  label: const Text('Send Verification Email'),
                ),
              ),
              const SizedBox(height: 32),
              const Text('Change Password', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: GmpcSizes.gap),
              TextField(
                controller: _confirmController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm New Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: ElevatedButton.icon(
                  onPressed: _busy ? null : _changePassword,
                  icon: const Icon(Icons.security_outlined),
                  label: Text(_busy ? 'Saving…' : 'Change Password'),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Changing either one signs out this device and removes saved '
                'fingerprint access and offline PIN. The next treasurer sets '
                'up fresh biometrics.',
                style: TextStyle(
                  fontSize: 16,
                  color: GmpcColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              const Text('Offline PIN', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Text(
                _hasPin
                    ? 'A 4–6 digit PIN is set. Use it on the login screen to '
                        'open the app without internet.'
                    : 'Set a 4–6 digit PIN so you can open the app without '
                        'internet after your first sign-in.',
                style: const TextStyle(
                  fontSize: 15,
                  color: GmpcColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _managePin,
                  icon: const Icon(Icons.pin_outlined),
                  label: Text(_hasPin ? 'Change PIN' : 'Set Offline PIN'),
                ),
              ),
              if (_hasPin) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: GmpcSizes.minTapHeight,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _removePin,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove PIN'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: GmpcColors.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PinSetupResult {
  const _PinSetupResult({required this.newPin, this.current});

  final String newPin;
  final String? current;
}

class _PinSetupDialog extends StatefulWidget {
  const _PinSetupDialog({required this.changing});

  final bool changing;

  @override
  State<_PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends State<_PinSetupDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final newPin = _newController.text.trim();
    if (!RegExp(r'^\d{4,6}$').hasMatch(newPin)) {
      setState(() => _error = 'Use 4 to 6 digits.');
      return;
    }
    if (newPin != _confirmController.text.trim()) {
      setState(() => _error = 'PINs do not match.');
      return;
    }
    Navigator.pop(
      context,
      _PinSetupResult(
        newPin: newPin,
        current: widget.changing ? _currentController.text.trim() : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.changing ? 'Change PIN' : 'Set Offline PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.changing) ...[
            TextField(
              controller: _currentController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Current PIN',
                counterText: '',
              ),
            ),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _newController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'New PIN (4–6 digits)',
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: 'Confirm new PIN',
              counterText: '',
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save PIN')),
      ],
    );
  }
}
