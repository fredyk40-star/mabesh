import 'package:flutter/material.dart';

import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/year_switcher.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/messaging_service.dart';
import 'welfare_actions.dart';

/// Welfare tab: choose a member and record or void their 12 monthly payments.
class WelfareScreen extends StatefulWidget {
  const WelfareScreen({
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
  State<WelfareScreen> createState() => _WelfareScreenState();
}

class _WelfareScreenState extends State<WelfareScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _dates = const LiveDateService();
  final _smsPreference = SmsPreference();

  List<Member> _members = const [];
  List<WelfarePayment> _payments = const [];
  WelfareSetting? _setting;
  String? _selectedMemberId;
  int _pendingHidden = 0;
  bool _busy = false;
  bool _smsEnabled = true;

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_onRefresh);
    _searchController.addListener(() => setState(() {}));
    _load();
    _loadSmsPreference();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_onRefresh);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onRefresh() => _load();

  @override
  void didUpdateWidget(WelfareScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year) {
      _selectedMemberId = null;
      _load();
    }
  }

  Future<void> _loadSmsPreference() async {
    final enabled = await _smsPreference.isEnabled();
    if (mounted) setState(() => _smsEnabled = enabled);
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.allMembers(),
      widget.database.paymentsForYear(widget.year),
      widget.database.settingForYear(widget.year),
    ]);
    if (!mounted) return;
    final allMembers = results[0] as List<Member>;
    setState(() {
      _pendingHidden = allMembers
          .where((member) => member.isActive && member.status == 'pending')
          .length;
      _members =
          allMembers
              .where((member) => member.isActive && member.status == 'active')
              .toList()
            ..sort(
              (a, b) =>
                  a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
            );
      _payments = results[1] as List<WelfarePayment>;
      _setting = results[2] as WelfareSetting?;
      if (_selectedMemberId != null &&
          !_members.any((member) => member.id == _selectedMemberId)) {
        _selectedMemberId = null;
      }
    });
  }

  List<Member> get _filteredMembers {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _members;
    return _members
        .where(
          (member) =>
              member.fullName.toLowerCase().contains(query) ||
              (member.phone ?? '').toLowerCase().contains(query) ||
              (member.memberCode ?? '').toLowerCase().contains(query) ||
              (member.groupName ?? '').toLowerCase().contains(query),
        )
        .toList();
  }

  Member? get _selectedMember {
    for (final member in _members) {
      if (member.id == _selectedMemberId) return member;
    }
    return null;
  }

  double get _monthlyAmount => _setting?.monthlyAmount ?? 20;

  int get _todayYear => _dates.currentYear();

  int get _todayMonth => _dates.now().month;

  bool get _isFutureYear => widget.year > _todayYear;

  bool _isFutureMonth(int month) =>
      _isFutureYear || (widget.year == _todayYear && month > _todayMonth);

  int get _dueThrough {
    if (_isFutureYear) return 0;
    return widget.year == _todayYear ? _todayMonth : 12;
  }

  List<WelfarePayment> _paymentsFor(String memberId) =>
      _payments.where((payment) => payment.memberId == memberId).toList();

  int _paidMonthsFor(String memberId) => _payments
      .where((p) => p.memberId == memberId && p.status == 'paid')
      .length;

  WelfareActions get _actions => WelfareActions(
    database: widget.database,
    year: widget.year,
    monthlyAmount: _monthlyAmount,
    smsEnabled: _smsEnabled,
  );

  void _selectMember(Member member) {
    setState(() => _selectedMemberId = member.id);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _onMonthTap(int month, WelfarePayment? payment) async {
    if (_isFutureMonth(month)) {
      WelfareActions.message(
        context,
        '${monthLabels[month - 1]} ${widget.year} has not started yet.',
      );
      return;
    }
    final member = _selectedMember;
    if (member == null) {
      WelfareActions.message(context, 'Choose an approved member first.');
      return;
    }
    if (!member.isActive || member.status != 'active') {
      WelfareActions.message(
        context,
        'Approve ${member.fullName} before recording welfare payments.',
      );
      return;
    }
    setState(() => _busy = true);
    final changed = await _actions.onMonthTap(
      context,
      member: member,
      month: month,
      payment: payment,
    );
    if (changed) {
      await _load();
      widget.refresh.notifyChanged();
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedMember;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            _header(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                GmpcSizes.pagePadding,
                16,
                GmpcSizes.pagePadding,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _selectedBanner(selected),
                  if (_pendingHidden > 0) ...[
                    const SizedBox(height: 12),
                    _pendingNotice(),
                  ],
                  const SizedBox(height: 12),
                  _monthGrid(selected),
                  const SizedBox(height: 8),
                  Text(
                    _isFutureYear
                        ? 'This year has not started yet.'
                        : 'Tap an open month to record. Tap a green month to void. '
                              'Locked months have not started yet.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: GmpcColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Choose a member',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: GmpcColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search name, phone or GMPC code',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_members.isEmpty)
                    _empty(
                      'No approved members yet. Add or approve a member first.',
                    )
                  else if (_filteredMembers.isEmpty)
                    _empty('No member matches your search.')
                  else
                    for (final member in _filteredMembers)
                      _memberTile(member, selected?.id == member.id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return GmpcPageHeader(
      title: 'Welfare',
      subtitle:
          '$_dueThrough month${_dueThrough == 1 ? '' : 's'} due  •  '
          '${formatMoney(_monthlyAmount, decimals: 0)} per month',
      actions: [
        YearSwitcher(year: widget.year, onChanged: widget.onYearChange),
      ],
    );
  }

  Widget _pendingNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GmpcColors.warningSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GmpcColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.hourglass_top_rounded,
            size: 20,
            color: GmpcColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$_pendingHidden pending registration'
              '${_pendingHidden == 1 ? '' : 's'} hidden. '
              'Approve in Members before recording payments.',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: GmpcColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectedBanner(Member? selected) {
    if (selected == null) {
      return Container(
        padding: const EdgeInsets.all(GmpcSizes.gap),
        decoration: BoxDecoration(
          color: GmpcColors.background,
          borderRadius: BorderRadius.circular(GmpcSizes.radius),
          border: Border.all(color: GmpcColors.border),
        ),
        child: const Row(
          children: [
            Icon(Icons.person_search_rounded, color: GmpcColors.textSecondary),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Choose a member below to record their payments.',
                style: TextStyle(fontSize: 15, color: GmpcColors.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    final paid = _paidMonthsFor(selected.id);
    final label = selected.memberCode ?? 'Pending ID';
    final unpaid = WelfareActions.unpaidDueMonths(
      _paymentsFor(selected.id),
      month: _dueThrough,
    );
    return Container(
      padding: const EdgeInsets.all(GmpcSizes.gap),
      decoration: BoxDecoration(
        color: GmpcColors.infoSurface,
        borderRadius: BorderRadius.circular(GmpcSizes.radius),
        border: Border.all(color: GmpcColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          MemberAvatar(
            name: selected.fullName,
            photoPath: selected.photoPath,
            photoUrl: selected.photoUrl,
            radius: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selected.fullName,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '$label  •  $paid of 12 months paid',
                  style: const TextStyle(
                    fontSize: 14,
                    color: GmpcColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (unpaid.isNotEmpty && (selected.phone ?? '').trim().isNotEmpty)
            IconButton(
              tooltip: 'Send reminder',
              onPressed: _busy
                  ? null
                  : () => _actions.sendReminder(
                      context,
                      member: selected,
                      payments: _paymentsFor(selected.id),
                      dueThrough: _dueThrough,
                    ),
              icon: const Icon(
                Icons.notifications_active_rounded,
                color: GmpcColors.primary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _monthGrid(Member? selected) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.95,
      children: [
        for (var month = 1; month <= 12; month++) _monthCell(month, selected),
      ],
    );
  }

  Widget _monthCell(int month, Member? selected) {
    final future = _isFutureMonth(month);
    final memberPayments = selected == null
        ? const <WelfarePayment>[]
        : _paymentsFor(selected.id);
    final paidPayments = memberPayments
        .where((item) => item.month == month && item.status == 'paid')
        .toList();
    final anyPayments = memberPayments
        .where((item) => item.month == month)
        .toList();
    final paid = paidPayments.isNotEmpty;
    final voided = !paid && anyPayments.isNotEmpty;

    final Color background;
    final Color foreground;
    final Color borderColor;
    final IconData icon;
    if (future) {
      background = GmpcColors.background;
      foreground = GmpcColors.textSecondary.withValues(alpha: 0.55);
      borderColor = GmpcColors.border;
      icon = Icons.lock_clock_rounded;
    } else if (selected == null) {
      background = GmpcColors.background;
      foreground = GmpcColors.textSecondary;
      borderColor = GmpcColors.border;
      icon = Icons.circle_outlined;
    } else if (paid) {
      background = GmpcColors.successSurface;
      foreground = GmpcColors.success;
      borderColor = GmpcColors.success.withValues(alpha: 0.4);
      icon = Icons.check_circle_rounded;
    } else if (voided) {
      background = GmpcColors.background;
      foreground = GmpcColors.textSecondary;
      borderColor = GmpcColors.border;
      icon = Icons.undo_rounded;
    } else if (month <= _dueThrough) {
      background = GmpcColors.warningSurface;
      foreground = GmpcColors.warning;
      borderColor = GmpcColors.warning.withValues(alpha: 0.3);
      icon = Icons.radio_button_unchecked_rounded;
    } else {
      background = GmpcColors.background;
      foreground = GmpcColors.textPrimary;
      borderColor = GmpcColors.border;
      icon = Icons.radio_button_unchecked_rounded;
    }

    return SizedBox(
      height: 70,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GmpcSizes.radius),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: (_busy || future || selected == null)
              ? null
              : () => _onMonthTap(month, paid ? paidPayments.first : null),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                monthLabels[month - 1],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
              const SizedBox(height: 2),
              Icon(icon, size: 20, color: foreground.withValues(alpha: 0.85)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _memberTile(Member member, bool selected) {
    final label = member.memberCode ?? 'Pending ID';
    final unpaid = WelfareActions.unpaidDueMonths(
      _paymentsFor(member.id),
      month: _dueThrough,
    );
    final subtitle = [
      if (member.phone != null && member.phone!.isNotEmpty) member.phone!,
      if (member.groupName != null && member.groupName!.isNotEmpty)
        member.groupName!,
    ].join('  •  ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected
            ? GmpcColors.primary.withValues(alpha: 0.07)
            : GmpcColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? GmpcColors.primary : GmpcColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _busy ? null : () => _selectMember(member),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                MemberAvatar(
                  name: member.fullName,
                  photoPath: member.photoPath,
                  photoUrl: member.photoUrl,
                  radius: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: GmpcColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        unpaid.isEmpty
                            ? '$label  •  Fully paid'
                            : '$label  •  ${unpaid.length} unpaid',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: unpaid.isEmpty
                              ? GmpcColors.success
                              : GmpcColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.chevron_right_rounded,
                  color: selected
                      ? GmpcColors.primary
                      : GmpcColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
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
