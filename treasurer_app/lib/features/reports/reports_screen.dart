import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/year_switcher.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/messaging_service.dart';
import '../welfare/member_picker_sheet.dart';
import '../welfare/welfare_actions.dart';
import '../welfare/reconciliation_screen.dart';
import '../notifications/notification_bell.dart';
import 'report_service.dart';

/// Reports tab: year totals plus CSV exports and a shareable monthly summary.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.year,
    required this.database,
    required this.refresh,
    required this.onYearChange,
  });

  final int year;
  final AppDatabase database;
  final AppRefresh refresh;
  final ValueChanged<int> onYearChange;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _dates = const LiveDateService();

  List<Member> _members = const [];
  List<WelfarePayment> _payments = const [];
  double _monthlyAmount = 20;
  bool _busy = false;
  bool _loaded = false;

  int get _year => widget.year;

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(ReportsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year) _load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.allMembers(),
      widget.database.paymentsForYear(_year),
      widget.database.settingForYear(_year),
    ]);
    if (!mounted) return;
    setState(() {
      _members = results[0] as List<Member>;
      _payments = results[1] as List<WelfarePayment>;
      _monthlyAmount = (results[2] as WelfareSetting?)?.monthlyAmount ?? 20;
      _loaded = true;
    });
  }

  List<Member> get _activeMembers => _members
      .where((member) => member.isActive && member.status == 'active')
      .toList();

  List<WelfarePayment> get _paidPayments =>
      _payments.where((payment) => payment.status == 'paid').toList();

  double get _collected =>
      _paidPayments.fold<double>(0, (sum, payment) => sum + payment.amount);

  double get _target => _activeMembers.length * _monthlyAmount * 12;

  int get _todayYear => _dates.currentYear();

  int get _todayMonth => _dates.now().month;

  int get _dueThrough {
    if (_year > _todayYear) return 0;
    return _year == _todayYear ? _todayMonth : 12;
  }

  int _unpaidFor(String memberId) {
    if (_dueThrough == 0) return 0;
    final paid = _payments
        .where((p) => p.memberId == memberId && p.status == 'paid')
        .map((p) => p.month)
        .toSet();
    return [
      for (var m = 1; m <= _dueThrough; m++)
        if (!paid.contains(m)) m,
    ].length;
  }

  double get _outstanding {
    final unpaid = _activeMembers.fold<int>(
      0,
      (sum, member) => sum + _unpaidFor(member.id),
    );
    return unpaid * _monthlyAmount;
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      _message('Could not create the file: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportYear() async {
    await _run(() async {
      final path = await ReportService.exportYearCsv(
        year: _year,
        members: _members,
        payments: _payments,
      );
      _message('Saved to $path');
    });
  }

  Future<void> _exportStatement() async {
    final member = await MemberPickerSheet.show(
      context,
      database: widget.database,
      year: _year,
    );
    if (member == null || !mounted) return;
    final payments = await widget.database.paymentsForMemberYear(
      member.id,
      _year,
    );
    if (!mounted) return;
    await _run(() async {
      final path = await ReportService.exportMemberStatementCsv(
        member: member,
        year: _year,
        payments: payments,
      );
      _message('Saved to $path');
    });
  }

  Future<void> _openReconciliation() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReconciliationScreen(
          database: widget.database,
          year: _year,
        ),
      ),
    );
    widget.refresh.notifyChanged();
  }

  List<double> get _monthlyTotals {
    final totals = List<double>.filled(12, 0);
    for (final payment in _paidPayments) {
      if (payment.month >= 1 && payment.month <= 12) {
        totals[payment.month - 1] += payment.amount;
      }
    }
    return totals;
  }

  Future<void> _showMonthlySummary() async {
    final month = _year == _todayYear ? _todayMonth : 12;
    final collected = _payments
        .where((p) => p.status == 'paid' && p.month == month)
        .fold<double>(0, (sum, p) => sum + p.amount);
    final expected = _activeMembers.length * _monthlyAmount;
    final text = ReportService.monthlySummaryText(
      year: _year,
      month: month,
      collected: collected,
      expected: expected,
      paidCount: _payments
          .where((p) => p.status == 'paid' && p.month == month)
          .length,
      activeMembers: _activeMembers.length,
      yearCollected: _collected,
      yearTarget: _target,
      outstanding: _outstanding,
    );
    if (!mounted) return;
    final phoneController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Monthly summary'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(text, style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 14),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Leadership phone (SMS/WhatsApp)',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          TextButton.icon(
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              _message('Summary copied.');
            },
          ),
          TextButton.icon(
            icon: const Icon(Icons.sms_outlined, size: 18),
            label: const Text('SMS'),
            onPressed: () async {
              final phone = phoneController.text.trim();
              if (phone.isEmpty) {
                _message('Enter a phone number first.');
                return;
              }
              final ok = await MessagingService().sendSms(
                phone: phone,
                body: text,
              );
              if (!ok) _message('Could not open the SMS app.');
            },
          ),
          TextButton.icon(
            icon: const Icon(Icons.chat_outlined, size: 18),
            label: const Text('WhatsApp'),
            onPressed: () async {
              final phone = phoneController.text.trim();
              if (phone.isEmpty) {
                _message('Enter a phone number first.');
                return;
              }
              final ok = await MessagingService().sendWhatsApp(
                phone: phone,
                body: text,
              );
              if (!ok) _message('Could not open WhatsApp.');
            },
          ),
        ],
      ),
    );
    phoneController.dispose();
  }

  Widget _monthlyCard() {
    final totals = _monthlyTotals;
    final maxTotal = totals.fold<double>(0, (max, value) {
      return value > max ? value : max;
    });
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(GmpcSizes.radiusCard),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Monthly collections', style: GmpcText.subtitle),
          const SizedBox(height: 12),
          for (var i = 0; i < 12; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 38,
                    child: Text(
                      monthLabels[i],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GmpcColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: maxTotal <= 0 ? 0 : totals[i] / maxTotal,
                        minHeight: 8,
                        backgroundColor: GmpcColors.border,
                        color: GmpcColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 100,
                    child: Text(
                      formatMoney(totals[i], decimals: 0),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: totals[i] > 0
                            ? GmpcColors.textPrimary
                            : GmpcColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            GmpcPageHeader(
              title: 'Reports',
              subtitle: 'Exports and summaries',
              actions: [
                NotificationBell(
                  database: widget.database,
                  year: _year,
                  refresh: widget.refresh,
                ),
                YearSwitcher(year: _year, onChanged: widget.onYearChange),
              ],
            ),
            if (!_loaded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  GmpcSizes.pagePadding,
                  18,
                  GmpcSizes.pagePadding,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _totalsCard(),
                    const SizedBox(height: 16),
                    _monthlyCard(),
                    const SizedBox(height: 20),
                    const Text(
                      'Reconciliation',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GmpcColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _actionCard(
                      icon: Icons.fact_check_outlined,
                      title: 'Reconcile a month',
                      subtitle:
                          'Compare recorded welfare with cash/MoMo counted for the month.',
                      onTap: _busy ? null : _openReconciliation,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Export',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GmpcColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _actionCard(
                      icon: Icons.table_view_rounded,
                      title: 'Year report (CSV)',
                      subtitle:
                          'Every payment for $_year with totals, ready for Excel.',
                      onTap: _busy ? null : _exportYear,
                    ),
                    const SizedBox(height: 10),
                    _actionCard(
                      icon: Icons.receipt_long_rounded,
                      title: 'Member statement (CSV)',
                      subtitle: 'One member’s payment history for the year.',
                      onTap: _busy ? null : _exportStatement,
                    ),
                    const SizedBox(height: 10),
                    _actionCard(
                      icon: Icons.share_rounded,
                      title: 'Monthly summary',
                      subtitle: 'Copy or send it on WhatsApp or SMS.',
                      onTap: _busy ? null : _showMonthlySummary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Files are saved in the app documents folder under '
                      'reports/. Open them from your file manager to share.',
                      style: GmpcText.caption,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _totalsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(GmpcSizes.radiusCard),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welfare $_year', style: GmpcText.subtitle),
          const SizedBox(height: 12),
          _row('Collected', formatMoney(_collected)),
          const SizedBox(height: 6),
          _row('Group target', formatMoney(_target)),
          const SizedBox(height: 6),
          _row(
            'Outstanding',
            formatMoney(_outstanding),
            color: _outstanding > 0 ? GmpcColors.warning : null,
          ),
          const SizedBox(height: 6),
          _row(
            'Payments',
            '${_paidPayments.length} recorded  •  '
                '${_activeMembers.length} active members',
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? color}) {
    return Row(
      children: [
        Expanded(child: Text(label, style: GmpcText.caption)),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color ?? GmpcColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: GmpcColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GmpcSizes.radiusCard),
        side: const BorderSide(color: GmpcColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: GmpcColors.infoSurface,
                  borderRadius: BorderRadius.circular(GmpcSizes.radiusSmall),
                ),
                child: Icon(icon, color: GmpcColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: GmpcText.caption),
                  ],
                ),
              ),
              if (_busy)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: GmpcColors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
