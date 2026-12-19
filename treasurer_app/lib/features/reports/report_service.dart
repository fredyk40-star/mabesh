import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../welfare/welfare_actions.dart';

/// Builds report text and CSV files for export. Files are saved in the app
/// documents folder under `reports/` and `receipts/`.
class ReportService {
  const ReportService();

  static String money(double value) => 'GH₵ ${value.toStringAsFixed(2)}';

  static String _cell(Object? value) {
    final text = (value ?? '').toString();
    if (text.contains(',') || text.contains('"') || text.contains('\n')) {
      return '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }

  static String _row(List<Object?> cells) => cells.map(_cell).join(',');

  static String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  static Future<String> _write(
    String folder,
    String fileName,
    String text,
  ) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}$folder');
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(text);
    return file.path;
  }

  static String _safeName(String value) =>
      value.trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');

  /// One CSV row per payment for the year, with totals at the end.
  static Future<String> exportYearCsv({
    required int year,
    required List<Member> members,
    required List<WelfarePayment> payments,
  }) async {
    final byId = {for (final member in members) member.id: member};
    final sorted = [...payments]
      ..sort((a, b) {
        final nameA = (byId[a.memberId]?.fullName ?? '').toLowerCase();
        final nameB = (byId[b.memberId]?.fullName ?? '').toLowerCase();
        final byName = nameA.compareTo(nameB);
        return byName != 0 ? byName : a.month.compareTo(b.month);
      });

    final lines = <String>[
      _row([
        'Member',
        'Code',
        'Year',
        'Month',
        'Amount',
        'Status',
        'Date',
        'Note',
        'Void reason',
      ]),
    ];
    var paidTotal = 0.0;
    var paidCount = 0;
    for (final payment in sorted) {
      final member = byId[payment.memberId];
      if (payment.status == 'paid') {
        paidTotal += payment.amount;
        paidCount++;
      }
      lines.add(
        _row([
          member?.fullName ?? 'Unknown member',
          member?.memberCode ?? '',
          year,
          monthLabels[payment.month - 1],
          payment.amount.toStringAsFixed(2),
          payment.status,
          _date(payment.paidAt),
          payment.note ?? '',
          payment.voidReason ?? '',
        ]),
      );
    }
    lines.add('');
    lines.add(
      _row([
        'Total paid',
        '',
        year,
        '',
        paidTotal.toStringAsFixed(2),
        '$paidCount payment(s)',
      ]),
    );
    return _write('reports', 'welfare_${year}_report.csv', lines.join('\n'));
  }

  /// Statement CSV for one member and one year.
  static Future<String> exportMemberStatementCsv({
    required Member member,
    required int year,
    required List<WelfarePayment> payments,
  }) async {
    final sorted = [...payments]..sort((a, b) => a.month.compareTo(b.month));
    final lines = <String>[
      _row(['Member', 'Code', 'Year']),
      _row([member.fullName, member.memberCode ?? '', year]),
      '',
      _row(['Month', 'Amount', 'Status', 'Date', 'Note', 'Void reason']),
    ];
    var paidTotal = 0.0;
    for (final payment in sorted) {
      if (payment.status == 'paid') paidTotal += payment.amount;
      lines.add(
        _row([
          monthLabels[payment.month - 1],
          payment.amount.toStringAsFixed(2),
          payment.status,
          _date(payment.paidAt),
          payment.note ?? '',
          payment.voidReason ?? '',
        ]),
      );
    }
    lines.add('');
    lines.add(_row(['Total paid', paidTotal.toStringAsFixed(2)]));
    final name = _safeName(member.fullName);
    return _write('reports', 'statement_${name}_$year.csv', lines.join('\n'));
  }

  /// WhatsApp/SMS text summary for one month.
  static String monthlySummaryText({
    required int year,
    required int month,
    required double collected,
    required double expected,
    required int paidCount,
    required int activeMembers,
    required double yearCollected,
    required double yearTarget,
    required double outstanding,
  }) {
    final now = const LiveDateService().formatDate(DateTime.now());
    return '${AppConstants.orgName}\n'
        'Welfare summary — ${monthLabels[month - 1]} $year\n'
        'Collected this month: ${money(collected)}\n'
        'Expected this month: ${money(expected)}\n'
        'Payments recorded: $paidCount\n'
        'Active members: $activeMembers\n'
        'Year collected: ${money(yearCollected)} of ${money(yearTarget)}\n'
        'Outstanding: ${money(outstanding)}\n'
        'Generated: $now';
  }
}
