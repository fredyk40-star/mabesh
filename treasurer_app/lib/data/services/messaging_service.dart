import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';

enum SmsSendMode { off, app, auto }

extension SmsSendModeLabel on SmsSendMode {
  String get label {
    switch (this) {
      case SmsSendMode.off:
        return 'Off';
      case SmsSendMode.app:
        return 'Open SMS app';
      case SmsSendMode.auto:
        return 'Auto-send (SIM)';
    }
  }

  String get description {
    switch (this) {
      case SmsSendMode.off:
        return 'Hide SMS buttons. WhatsApp still works.';
      case SmsSendMode.app:
        return 'Open the phone SMS app with the message ready. You tap Send.';
      case SmsSendMode.auto:
        return 'Send automatically using this phone\'s SIM. If sending fails, you\'ll see why.';
    }
  }
}

class SmsSendResult {
  const SmsSendResult({required this.ok, this.reason});

  final bool ok;
  final String? reason;
}

/// Stored SMS mode. Migrates old `sms_share_enabled` bool.
class SmsPreference {
  static const _modeKey = 'sms_send_mode';
  static const _legacyKey = 'sms_share_enabled';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<SmsSendMode> getMode() async {
    final value = await _storage.read(key: _modeKey);
    switch (value) {
      case 'off':
        return SmsSendMode.off;
      case 'auto':
        return SmsSendMode.auto;
      case 'app':
        return SmsSendMode.app;
    }
    final legacy = await _storage.read(key: _legacyKey);
    if (legacy == 'false') return SmsSendMode.off;
    return SmsSendMode.app;
  }

  Future<void> setMode(SmsSendMode mode) async {
    final value = switch (mode) {
      SmsSendMode.off => 'off',
      SmsSendMode.app => 'app',
      SmsSendMode.auto => 'auto',
    };
    await _storage.write(key: _modeKey, value: value);
    // Keep legacy key in sync for older builds/readers.
    await _storage.write(key: _legacyKey, value: mode == SmsSendMode.off ? 'false' : 'true');
  }

  /// Back-compat for older call sites.
  Future<bool> isEnabled() async => (await getMode()) != SmsSendMode.off;
}

/// Builds receipt and reminder texts and sends them by SMS or WhatsApp.
class MessagingService {
  static const MethodChannel _smsChannel = MethodChannel('gmpc/sms');

  static String normalizePhone(String? raw) {
    var digits = (raw ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+')) return digits;
    if (digits.startsWith('00')) return '+${digits.substring(2)}';
    if (digits.startsWith('0') && digits.length == 10) {
      return '+233${digits.substring(1)}';
    }
    if (digits.length == 9) return '+233$digits';
    return digits;
  }

  static String receiptText({
    required String memberName,
    required String memberCode,
    required String monthLabel,
    required int year,
    required double amount,
    required DateTime paidAt,
    String? note,
  }) {
    final date =
        '${paidAt.day.toString().padLeft(2, '0')}/'
        '${paidAt.month.toString().padLeft(2, '0')}/${paidAt.year}';
    return '${AppConstants.orgName} - Welfare receipt\n'
        'Member: $memberName ($memberCode)\n'
        'Month: $monthLabel $year\n'
        'Amount: GHS ${amount.toStringAsFixed(2)}\n'
        '${(note ?? '').isEmpty ? '' : 'Note: $note\n'}'
        'Date: $date\n'
        'Thank you.';
  }

  static String reminderText({
    required String memberName,
    required String memberCode,
    required int year,
    required List<String> unpaidMonths,
    required double totalDue,
  }) {
    return 'Dear $memberName ($memberCode),\n'
        '${AppConstants.orgName} welfare arrears for $year:\n'
        'Unpaid months: ${unpaidMonths.join(', ')}\n'
        'Total due: GHS ${totalDue.toStringAsFixed(2)}\n'
        'Please pay the treasurer. Thank you.';
  }

  Future<bool> openSmsApp({required String phone, required String body}) async {
    final number = normalizePhone(phone);
    if (number.isEmpty) return false;
    final uri = Uri(
      scheme: 'sms',
      path: number,
      queryParameters: {'body': body},
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Back-compat name.
  Future<bool> sendSms({required String phone, required String body}) =>
      openSmsApp(phone: phone, body: body);

  Future<SmsSendResult> sendSmsAuto({
    required String phone,
    required String body,
  }) async {
    final number = normalizePhone(phone);
    if (number.isEmpty) {
      return const SmsSendResult(ok: false, reason: 'No valid phone number.');
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      final opened = await openSmsApp(phone: number, body: body);
      return SmsSendResult(
        ok: opened,
        reason: opened ? null : 'Auto-send is only available on Android phones.',
      );
    }
    try {
      final result = await _smsChannel.invokeMapMethod<String, Object?>(
        'send',
        {'phone': number, 'message': body},
      );
      final ok = result?['ok'] == true;
      final reason = result?['reason'] as String?;
      return SmsSendResult(ok: ok, reason: reason);
    } on MissingPluginException {
      final opened = await openSmsApp(phone: number, body: body);
      return SmsSendResult(
        ok: opened,
        reason: opened ? null : 'Auto-send is unavailable on this device.',
      );
    } on PlatformException catch (e) {
      return SmsSendResult(
        ok: false,
        reason: e.message ?? 'SMS could not be sent. Check SIM service/SMS balance.',
      );
    } catch (_) {
      return SmsSendResult(
        ok: false,
        reason: 'SMS could not be sent. Check SIM service/SMS balance, then try again.',
      );
    }
  }

  Future<bool> sendWhatsApp({
    required String phone,
    required String body,
  }) async {
    final digits = normalizePhone(phone).replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return false;
    final uri = Uri.https('wa.me', '/$digits', {'text': body});
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
