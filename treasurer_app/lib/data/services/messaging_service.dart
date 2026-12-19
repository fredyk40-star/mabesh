import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';

/// Stored switch for sharing receipts and reminders by SMS.
/// Default is on. The treasurer can turn it off in Welfare Settings.
class SmsPreference {
  static const _key = 'sms_share_enabled';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<bool> isEnabled() async {
    final value = await _storage.read(key: _key);
    return value != 'false';
  }

  Future<void> setEnabled(bool enabled) =>
      _storage.write(key: _key, value: enabled ? 'true' : 'false');
}

/// Builds receipt and reminder texts and opens the phone's own SMS app or
/// WhatsApp. SMS uses the device's default SIM; the treasurer taps Send.
class MessagingService {
  /// Turns 0244123456 or +233244123456 into +233244123456.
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
    final date = '${paidAt.day.toString().padLeft(2, '0')}/'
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

  Future<bool> sendSms({required String phone, required String body}) async {
    final number = normalizePhone(phone);
    if (number.isEmpty) return false;
    final uri = Uri(
      scheme: 'sms',
      path: number,
      queryParameters: {'body': body},
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<bool> sendWhatsApp({required String phone, required String body}) async {
    final digits = normalizePhone(phone).replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return false;
    final uri = Uri.https('wa.me', '/$digits', {'text': body});
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
