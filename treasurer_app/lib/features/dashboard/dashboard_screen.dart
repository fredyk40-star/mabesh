import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/year_switcher.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/messaging_service.dart';
import '../../data/services/sync_service.dart';
import '../../data/services/sync_status_store.dart';
import '../members/member_profile_screen.dart';
import '../members/member_registration_screen.dart';
import '../settings/welfare_setup_screen.dart';
import '../welfare/arrears_screen.dart';
import '../welfare/welfare_actions.dart';
import 'recent_payments_carousel.dart';
import '../notifications/notification_bell.dart';

/// Home tab: overview of the welfare year with money, member and payment
/// statistics, quick actions, trend and recent activity.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.year,
    required this.database,
    required this.refresh,
    required this.onOpenTab,
    required this.onYearChange,
    this.active = true,
  });

  final int year;
  final AppDatabase database;
  final AppRefresh refresh;
  final ValueChanged<int> onOpenTab;
  final ValueChanged<int> onYearChange;

  /// False while another bottom tab is showing.
  final bool active;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _dates = const LiveDateService();
  final _syncStatus = const SyncStatusStore();
  final _smsPreference = SmsPreference();

  late final SyncService _syncService;
  int get _year => widget.year;

  List<Member> _members = const [];
  List<WelfarePayment> _payments = const [];
  List<WelfarePayment> _priorPayments = const [];
  WelfareSetting? _setting;
  WelfareSetting? _priorSetting;
  int _pendingSync = 0;
  DateTime? _lastSync;
  SmsSendMode _smsMode = SmsSendMode.app;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _syncService = SyncService(database: widget.database);
    widget.refresh.addListener(_onRefresh);
    _load();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year) _load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() => _load();

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.allMembers(),
      widget.database.paymentsForYear(_year),
      widget.database.paymentsForYear(_year - 1),
      widget.database.settingForYear(_year),
      widget.database.settingForYear(_year - 1),
      widget.database.pendingOutboxCount(),
      _syncStatus.lastSync(),
      _smsPreference.getMode(),
    ]);
    if (!mounted) return;
    setState(() {
      _members = results[0] as List<Member>;
      _payments = results[1] as List<WelfarePayment>;
      _priorPayments = results[2] as List<WelfarePayment>;
      _setting = results[3] as WelfareSetting?;
      _priorSetting = results[4] as WelfareSetting?;
      _pendingSync = results[5] as int;
      _lastSync = results[6] as DateTime?;
      _smsMode = results[7] as SmsSendMode;
    });
  }

  List<Member> get _activeMembers => _members
      .where((member) => member.isActive && member.status == 'active')
      .toList();

  List<WelfarePayment> get _paidPayments =>
      _payments.where((payment) => payment.status == 'paid').toList();

  double get _monthlyAmount => _setting?.monthlyAmount ?? 20;

  double get _collected =>
      _paidPayments.fold<double>(0, (sum, payment) => sum + payment.amount);

  /// Stored `annual_target` is one member's yearly contribution. The group
  /// target is what all currently active members should pay together.
  double get _perMemberTarget =>
      _setting?.annualTarget ?? (_monthlyAmount * 12);

  double get _groupTarget => _perMemberTarget * _activeMembers.length;

  double get _progress =>
      _groupTarget <= 0 ? 0 : (_collected / _groupTarget).clamp(0.0, 1.0);

  int get _todayYear => _dates.currentYear();

  int get _todayMonth => _dates.now().month;

  bool get _isFutureYear => _year > _todayYear;

  int get _dueThrough {
    if (_isFutureYear) return 0;
    return _year == _todayYear ? _todayMonth : 12;
  }

  int _unpaidDueFor(String memberId) {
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

  double get _arrearsTotal {
    if (_dueThrough == 0) return 0;
    final total = _activeMembers.fold<int>(
      0,
      (sum, member) => sum + _unpaidDueFor(member.id),
    );
    return total * _monthlyAmount;
  }

  int get _membersInArrears =>
      _activeMembers.where((member) => _unpaidDueFor(member.id) > 0).length;

  int get _pendingCount => _members
      .where((member) => member.isActive && member.status == 'pending')
      .length;

  double get _collectedThisMonth {
    if (_year != _todayYear) return _collected;
    return _payments
        .where((p) => p.status == 'paid' && p.month == _todayMonth)
        .fold<double>(0, (sum, p) => sum + p.amount);
  }

  String get _carryOverLine {
    final monthly = _priorSetting?.monthlyAmount ?? _monthlyAmount;
    final expected = monthly * 12;
    final paid = _priorPayments
        .where((payment) => payment.status == 'paid')
        .fold<double>(0, (sum, payment) => sum + payment.amount);
    final balance = expected - paid > 0 ? expected - paid : 0.0;
    if (_setting?.carryOverUnpaid ?? false) {
      return 'Carry-over arrears from ${_year - 1}: ${formatMoney(balance)}';
    }
    return 'Fresh start — ${_year - 1} history kept';
  }

  String get _syncLabel {
    if (_pendingSync > 0) {
      return '$_pendingSync change${_pendingSync == 1 ? '' : 's'} waiting to sync';
    }
    if (_lastSync != null) {
      return 'All synced  •  ${_dates.formatDateTime(_lastSync!)}';
    }
    return 'All changes synced';
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openWelfareSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WelfareSetupScreen(
          year: _year,
          database: widget.database,
          existing: _setting,
        ),
      ),
    );
    await _load();
    widget.refresh.notifyChanged();
  }

  Future<void> _addMember() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemberRegistrationScreen(database: widget.database),
      ),
    );
    widget.refresh.notifyChanged();
  }

  Future<void> _openProfile(Member member) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemberProfileScreen(
          database: widget.database,
          memberId: member.id,
          year: _year,
          refresh: widget.refresh,
        ),
      ),
    );
    widget.refresh.notifyChanged();
  }

  Future<void> _sync() async {
    setState(() => _busy = true);
    try {
      final result = await _syncService.syncNow();
      final clean = result.errors.isEmpty && result.failed == 0;
      if (clean) await _syncStatus.markSynced();
      final text = result.errors.isEmpty
          ? result.summary
          : '${result.summary} Issues: ${result.errors.join('; ')}';
      if (mounted) _message(text);
      await _load();
      widget.refresh.notifyChanged();
    } catch (e) {
      if (mounted) _message('Sync failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openBulkReminders() async {
    final byMember = <String, List<WelfarePayment>>{};
    for (final payment in _payments) {
      byMember.putIfAbsent(payment.memberId, () => []).add(payment);
    }
    await WelfareActions(
      database: widget.database,
      year: _year,
      monthlyAmount: _monthlyAmount,
      smsMode: _smsMode,
    ).showBulkReminders(
      context,
      members: _activeMembers,
      paymentsByMember: byMember,
      dueThrough: _dueThrough,
    );
  }

  Future<void> _openArrears() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ArrearsScreen(
          database: widget.database,
          year: _year,
          refresh: widget.refresh,
        ),
      ),
    );
    widget.refresh.notifyChanged();
  }

  List<({String label, double total})> get _trend {
    final entries = <({String label, double total})>[];
    if (_isFutureYear) return entries;
    final lastMonth = _year == _todayYear ? _todayMonth : 12;
    final start = lastMonth - 5 < 1 ? 1 : lastMonth - 5;
    for (var m = start; m <= lastMonth; m++) {
      final total = _payments
          .where((p) => p.status == 'paid' && p.month == m)
          .fold<double>(0, (sum, p) => sum + p.amount);
      entries.add((label: monthLabels[m - 1], total: total));
    }
    return entries;
  }

  // ---------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final active = _activeMembers;
    final paidCount = _paidPayments.length;
    final monthTarget = active.length * _monthlyAmount;
    final monthProgress = _year != _todayYear
        ? _progress
        : (monthTarget <= 0
              ? 0.0
              : (_collectedThisMonth / monthTarget).clamp(0.0, 1.0));
    final recentPayments = [..._paidPayments]
      ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
    final membersById = {for (final member in _members) member.id: member};
    final arrearsMembers =
        active.where((member) => _unpaidDueFor(member.id) > 0).toList()
          ..sort((a, b) => _unpaidDueFor(b.id).compareTo(_unpaidDueFor(a.id)));

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _sync,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _header(active.length, paidCount),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                GmpcSizes.pagePadding,
                18,
                GmpcSizes.pagePadding,
                28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _statsGrid(active.length, paidCount),
                  const SizedBox(height: 16),
                  _monthCard(monthProgress, active.length),
                  const SizedBox(height: 16),
                  _progressCard(active.length),
                  if (_trend.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _trendCard(),
                  ],
                  const SizedBox(height: 24),
                  _sectionTitle('Quick actions'),
                  const SizedBox(height: 12),
                  _quickActions(),
                  const SizedBox(height: 24),
                  if (arrearsMembers.isNotEmpty) ...[
                    Row(
                      children: [
                        Expanded(child: _sectionTitle('Needs follow-up')),
                        TextButton(
                          onPressed: _openBulkReminders,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Remind all'),
                        ),
                        TextButton(
                          onPressed: _openArrears,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('View all'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    _followUpCarousel(arrearsMembers),
                    const SizedBox(height: 20),
                  ],
                  Row(
                    children: [
                      Expanded(child: _sectionTitle('Recent payments')),
                      TextButton(
                        onPressed: () => widget.onOpenTab(1),
                        child: const Text('Record'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (recentPayments.isEmpty)
                    _emptyCard('No payments recorded for $_year yet.')
                  else
                    RecentPaymentsCarousel(
                      payments: recentPayments,
                      membersById: membersById,
                      year: _year,
                      dates: _dates,
                      active: widget.active,
                      onOpenMember: _openProfile,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(int memberCount, int paidCount) {
    final percent = (_progress * 100).round();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GmpcColors.primaryDark,
            GmpcColors.primary,
            GmpcColors.accent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(AppConstants.logoAsset),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dashboard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      AppConstants.orgName,
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              NotificationBell(
                database: widget.database,
                year: _year,
                refresh: widget.refresh,
              ),
              IconButton(
                tooltip: 'Welfare settings',
                color: Colors.white,
                icon: const Icon(Icons.tune_rounded),
                onPressed: _busy ? null : _openWelfareSettings,
              ),
              IconButton(
                tooltip: 'Sync now',
                color: Colors.white,
                icon: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.sync_rounded),
                onPressed: _busy ? null : _sync,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  _dates.formatDate(_dates.now()),
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ),
              YearSwitcher(
                year: widget.year,
                onChanged: widget.onYearChange,
                enabled: !_busy,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total collected this year',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatMoney(_collected),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$percent%',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: GmpcColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Target ${formatMoney(_groupTarget)}  •  '
                  '$memberCount member${memberCount == 1 ? '' : 's'}  •  '
                  '$paidCount payment${paidCount == 1 ? '' : 's'}',
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                _pendingSync > 0
                    ? Icons.cloud_upload_outlined
                    : Icons.cloud_done_outlined,
                size: 16,
                color: Colors.white70,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _syncLabel,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statsGrid(int memberCount, int paidCount) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _statTile(
                icon: Icons.groups_rounded,
                color: GmpcColors.primary,
                background: GmpcColors.infoSurface,
                label: 'Members',
                value: '$memberCount',
                hint: _pendingCount > 0
                    ? '$_pendingCount pending approval'
                    : 'Active members',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statTile(
                icon: Icons.receipt_long_rounded,
                color: GmpcColors.success,
                background: GmpcColors.successSurface,
                label: 'Payments',
                value: '$paidCount',
                hint: 'This welfare year',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statTile(
                icon: Icons.savings_rounded,
                color: GmpcColors.accent,
                background: GmpcColors.infoSurface,
                label: 'Outstanding',
                value: formatMoney(_arrearsTotal, decimals: 0),
                hint: _dueThrough == 0
                    ? 'Year not started'
                    : '$_membersInArrears in arrears',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statTile(
                icon: Icons.person_add_alt_1_rounded,
                color: GmpcColors.warning,
                background: GmpcColors.warningSurface,
                label: 'Pending approval',
                value: '$_pendingCount',
                hint: 'Awaiting approval',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statTile({
    required IconData icon,
    required Color color,
    required Color background,
    required String label,
    required String value,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GmpcColors.border),
        boxShadow: const [
          BoxShadow(
            color: GmpcColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: GmpcColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: GmpcColors.textPrimary,
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: const TextStyle(
              fontSize: 12,
              color: GmpcColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _monthCard(double progress, int memberCount) {
    final label = _year == _todayYear
        ? monthLabels[_todayMonth - 1]
        : 'Year summary';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: GmpcColors.infoSurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: GmpcColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _year == _todayYear
                      ? 'Collected in $label $_year'
                      : 'Collected in $_year',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: GmpcColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatMoney(_collectedThisMonth),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: GmpcColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: GmpcColors.border,
                    color: GmpcColors.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _year == _todayYear
                      ? '$memberCount active '
                            'member${memberCount == 1 ? '' : 's'}  •  '
                            '${formatMoney(memberCount * _monthlyAmount)} expected'
                      : '${_paidPayments.length} payment'
                            '${_paidPayments.length == 1 ? '' : 's'}  •  '
                            '${formatMoney(_groupTarget)} target',
                  style: const TextStyle(
                    fontSize: 12,
                    color: GmpcColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressCard(int memberCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Group target: ${formatMoney(_groupTarget)}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: GmpcColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$memberCount active member${memberCount == 1 ? '' : 's'}  ×  '
            '${formatMoney(_perMemberTarget)} each',
            style: const TextStyle(
              fontSize: 13,
              color: GmpcColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                (_setting?.carryOverUnpaid ?? false)
                    ? Icons.history_rounded
                    : Icons.check_circle_outline_rounded,
                size: 18,
                color: GmpcColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _carryOverLine,
                  style: const TextStyle(
                    fontSize: 14,
                    color: GmpcColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _trendCard() {
    final data = _trend;
    final maxTotal = data.fold<double>(
      0,
      (max, entry) => entry.total > max ? entry.total : max,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Collection trend',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: GmpcColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Last months of this welfare year',
            style: TextStyle(fontSize: 12, color: GmpcColors.textSecondary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final entry in data)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              entry.total > 0
                                  ? entry.total.toStringAsFixed(0)
                                  : '0',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: GmpcColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final available = constraints.maxHeight;
                                final ratio = maxTotal <= 0
                                    ? 0.08
                                    : (entry.total / maxTotal).clamp(0.08, 1.0);
                                final barHeight = (available * ratio).clamp(
                                  6.0,
                                  available,
                                );
                                return Align(
                                  alignment: Alignment.bottomCenter,
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: barHeight,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: entry.total > 0
                                              ? [
                                                  GmpcColors.accent,
                                                  GmpcColors.primary,
                                                ]
                                              : [
                                                  GmpcColors.border,
                                                  GmpcColors.border,
                                                ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(6),
                                            ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              entry.label,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: GmpcColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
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

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: GmpcColors.textPrimary,
      ),
    );
  }

  Widget _quickActions() {
    return Row(
      children: [
        Expanded(
          child: _actionTile(
            icon: Icons.payments_rounded,
            color: GmpcColors.primary,
            label: 'Record',
            onTap: () => widget.onOpenTab(1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionTile(
            icon: Icons.person_add_alt_1_rounded,
            color: GmpcColors.accent,
            label: 'Add member',
            onTap: _addMember,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionTile(
            icon: Icons.groups_rounded,
            color: GmpcColors.success,
            label: 'Members',
            onTap: () => widget.onOpenTab(2),
          ),
        ),
      ],
    );
  }

  Widget _actionTile({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: GmpcColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: GmpcColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: GmpcColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _followUpCarousel(List<Member> arrearsMembers) {
    const cardWidth = 220.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            itemCount: arrearsMembers.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final member = arrearsMembers[index];
              final unpaid = _unpaidDueFor(member.id);
              final due = unpaid * _monthlyAmount;
              return SizedBox(
                width: cardWidth,
                child: Material(
                  color: GmpcColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: GmpcColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openProfile(member),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              MemberAvatar(
                                name: member.fullName,
                                photoPath: member.photoPath,
                                photoUrl: member.photoUrl,
                                radius: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  member.fullName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: GmpcColors.textPrimary,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            formatMoney(due),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: GmpcColors.error,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '$unpaid unpaid month${unpaid == 1 ? '' : 's'} • Tap to open',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: GmpcColors.textSecondary,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: GmpcColors.textSecondary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (arrearsMembers.length > 1) ...[
          const SizedBox(height: 6),
          Text(
            'Swipe to see ${arrearsMembers.length} members needing follow-up.',
            style: const TextStyle(fontSize: 12, color: GmpcColors.textSecondary),
          ),
        ],
      ],
    );
  }

  Widget _emptyCard(String text) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, color: GmpcColors.textSecondary),
      ),
    );
  }
}
