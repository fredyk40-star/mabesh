import 'package:flutter/material.dart';

import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/member_avatar.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/messaging_service.dart';
import 'member_picker_sheet.dart';
import 'welfare_actions.dart';
import '../notifications/notification_bell.dart';

enum _MemberFilter { all, needsFollowUp, upToDate }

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
  Map<String, List<WelfarePayment>> _paymentsByMember = const {};
  WelfareSetting? _setting;
  String? _selectedMemberId;
  int _pendingHidden = 0;
  bool _busy = false;
  SmsSendMode _smsMode = SmsSendMode.app;
  _MemberFilter _memberFilter = _MemberFilter.all;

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
    final mode = await _smsPreference.getMode();
    if (mounted) setState(() => _smsMode = mode);
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.allMembers(),
      widget.database.paymentsForYear(widget.year),
      widget.database.settingForYear(widget.year),
    ]);
    if (!mounted) return;
    final allMembers = results[0] as List<Member>;
    final yearPayments = results[1] as List<WelfarePayment>;
    final paymentsByMember = <String, List<WelfarePayment>>{};
    for (final payment in yearPayments) {
      (paymentsByMember[payment.memberId] ??= <WelfarePayment>[]).add(payment);
    }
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
      _payments = yearPayments;
      _paymentsByMember = paymentsByMember;
      _setting = results[2] as WelfareSetting?;
      if (_selectedMemberId != null &&
          !_members.any((member) => member.id == _selectedMemberId)) {
        _selectedMemberId = null;
      }
    });
  }

  List<Member> get _filteredMembers {
    final query = _searchController.text.trim().toLowerCase();
    return _members
        .where(
          (member) =>
              (query.isEmpty ||
                  member.fullName.toLowerCase().contains(query) ||
                  (member.phone ?? '').toLowerCase().contains(query) ||
                  (member.memberCode ?? '').toLowerCase().contains(query) ||
                  (member.groupName ?? '').toLowerCase().contains(query)) &&
              switch (_memberFilter) {
                _MemberFilter.all => true,
                _MemberFilter.needsFollowUp => WelfareActions.unpaidDueMonths(
                  _paymentsFor(member.id),
                  month: _dueThrough,
                ).isNotEmpty,
                _MemberFilter.upToDate => WelfareActions.unpaidDueMonths(
                  _paymentsFor(member.id),
                  month: _dueThrough,
                ).isEmpty,
              },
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
      _paymentsByMember[memberId] ?? const [];

  double get _collectedAmount => _payments
      .where((payment) => payment.status == 'paid')
      .fold(0.0, (total, payment) => total + payment.amount);

  double get _outstandingAmount =>
      _members.fold<int>(
        0,
        (total, member) =>
            total +
            WelfareActions.unpaidDueMonths(
              _paymentsFor(member.id),
              month: _dueThrough,
            ).length,
      ) *
      _monthlyAmount;

  int get _upToDateCount => _members
      .where(
        (member) => WelfareActions.unpaidDueMonths(
          _paymentsFor(member.id),
          month: _dueThrough,
        ).isEmpty,
      )
      .length;

  int _paidMonthsFor(String memberId) => _paymentsFor(
    memberId,
  ).where((payment) => payment.status == 'paid').length;

  WelfareActions get _actions => WelfareActions(
    database: widget.database,
    year: widget.year,
    monthlyAmount: _monthlyAmount,
    smsMode: _smsMode,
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

  Future<void> _openMemberPicker() async {
    final member = await MemberPickerSheet.show(
      context,
      database: widget.database,
      year: widget.year,
    );
    if (!mounted || member == null) return;
    _selectMember(member);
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            _header(),
            const SizedBox(height: 18),
            _summary(),
            if (_pendingHidden > 0) ...[
              const SizedBox(height: 14),
              _pendingNotice(),
            ],
            const SizedBox(height: 18),
            _selectedBanner(selected),
            if (selected != null) ...[
              const SizedBox(height: 20),
              _monthSection(selected),
            ],
            const SizedBox(height: 26),
            _memberSection(selected),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: GmpcColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welfare',
                style: TextStyle(
                  color: GmpcColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${formatMoney(_monthlyAmount, decimals: 0)} per month · '
                '$_dueThrough month${_dueThrough == 1 ? '' : 's'} due',
                style: const TextStyle(
                  color: GmpcColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        NotificationBell(
          database: widget.database,
          year: widget.year,
          refresh: widget.refresh,
          color: GmpcColors.primary,
        ),
        const SizedBox(width: 4),
        _yearControl(),
      ],
    );
  }

  Widget _yearControl() {
    final canGoForward = widget.year < _todayYear;
    return Container(
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Previous year',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
            onPressed: () => widget.onYearChange(widget.year - 1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Text(
            '${widget.year}',
            style: const TextStyle(
              color: GmpcColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            tooltip: 'Next year',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
            onPressed: canGoForward
                ? () => widget.onYearChange(widget.year + 1)
                : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }

  Widget _summary() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            label: 'COLLECTED',
            value: formatMoney(_collectedAmount, decimals: 0),
            color: GmpcColors.success,
            icon: Icons.south_west_rounded,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            label: 'OUTSTANDING',
            value: formatMoney(_outstandingAmount, decimals: 0),
            color: GmpcColors.warning,
            icon: Icons.schedule_rounded,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            label: 'UP TO DATE',
            value: '$_upToDateCount/${_members.length}',
            color: GmpcColors.primary,
            icon: Icons.verified_outlined,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(GmpcSizes.radiusCard),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: GmpcColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthSection(Member selected) {
    final paid = _paidMonthsFor(selected.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Monthly payments',
                style: TextStyle(
                  color: GmpcColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '$paid of 12 paid',
              style: const TextStyle(
                color: GmpcColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _monthGrid(selected),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _legendItem(GmpcColors.success, 'Paid'),
            _legendItem(GmpcColors.warning, 'Due'),
            _legendItem(GmpcColors.textSecondary, 'Voided'),
            _legendItem(GmpcColors.border, 'Upcoming'),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _isFutureYear
              ? 'Payments will be available when ${widget.year} begins.'
              : 'Tap a month to record payment. Tap a paid month to void it.',
          style: const TextStyle(color: GmpcColors.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  Widget _memberSection(Member? selected) {
    final filtered = _filteredMembers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Members',
                style: TextStyle(
                  color: GmpcColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${_members.length} approved',
              style: const TextStyle(
                color: GmpcColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search name, phone, group or code',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: _searchController.clear,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            _filterChip(_MemberFilter.all, 'All'),
            _filterChip(_MemberFilter.needsFollowUp, 'Needs follow-up'),
            _filterChip(_MemberFilter.upToDate, 'Up to date'),
          ],
        ),
        const SizedBox(height: 12),
        if (_members.isEmpty)
          _empty('No approved members yet. Add or approve a member first.')
        else if (filtered.isEmpty)
          _empty('No member matches these filters.')
        else
          for (final member in filtered)
            _memberTile(member, selected?.id == member.id),
      ],
    );
  }

  Widget _filterChip(_MemberFilter filter, String label) {
    final selected = _memberFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _memberFilter = filter),
      labelStyle: TextStyle(
        color: selected ? GmpcColors.primary : GmpcColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: GmpcColors.background,
      selectedColor: GmpcColors.infoSurface,
      side: BorderSide(
        color: selected ? GmpcColors.primary : GmpcColors.border,
      ),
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: GmpcColors.background,
          borderRadius: BorderRadius.circular(GmpcSizes.radiusCard),
          border: Border.all(color: GmpcColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: GmpcColors.infoSurface,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.person_search_rounded,
                    color: GmpcColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _members.isEmpty
                            ? 'No approved members'
                            : 'Select a member',
                        style: const TextStyle(
                          color: GmpcColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _members.isEmpty
                            ? 'Approve members before recording payments.'
                            : 'View their payments and record what is due.',
                        style: const TextStyle(
                          color: GmpcColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _members.isEmpty ? null : _openMemberPicker,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(GmpcSizes.minTapHeight),
              ),
              icon: const Icon(Icons.person_search_rounded),
              label: const Text('Choose member'),
            ),
          ],
        ),
      );
    }

    final paid = _paidMonthsFor(selected.id);
    final unpaid = WelfareActions.unpaidDueMonths(
      _paymentsFor(selected.id),
      month: _dueThrough,
    );
    final details = [
      if (selected.memberCode != null) selected.memberCode!,
      if (selected.groupName?.isNotEmpty == true) selected.groupName!,
    ].join('  ·  ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(GmpcSizes.radiusCard),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MemberAvatar(
                name: selected.fullName,
                photoPath: selected.photoPath,
                photoUrl: selected.photoUrl,
                radius: 25,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected.fullName,
                      style: const TextStyle(
                        color: GmpcColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        details,
                        style: const TextStyle(
                          color: GmpcColors.textSecondary,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '$paid of 12 months paid',
                      style: const TextStyle(
                        color: GmpcColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Change member',
                onPressed: _busy ? null : _openMemberPicker,
                icon: const Icon(Icons.swap_horiz_rounded),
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
                    Icons.notifications_active_outlined,
                    color: GmpcColors.primary,
                  ),
                ),
            ],
          ),
          if (unpaid.isNotEmpty) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy ? null : () => _onMonthTap(unpaid.first, null),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(GmpcSizes.minTapHeight),
                ),
                icon: const Icon(Icons.add_card_rounded),
                label: Text('Record ${monthLabels[unpaid.first - 1]} payment'),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: GmpcColors.successSurface,
                borderRadius: BorderRadius.circular(GmpcSizes.radiusSmall),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: GmpcColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _dueThrough == 0
                          ? 'No payments are due yet.'
                          : 'Up to date for all due months.',
                      style: const TextStyle(
                        color: GmpcColors.success,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
    final unpaid = WelfareActions.unpaidDueMonths(
      _paymentsFor(member.id),
      month: _dueThrough,
    );
    final statusLabel = _dueThrough == 0
        ? 'Not due'
        : unpaid.isEmpty
        ? 'Up to date'
        : '${unpaid.length} due';
    final statusColor = _dueThrough == 0
        ? GmpcColors.primary
        : unpaid.isEmpty
        ? GmpcColors.success
        : GmpcColors.warning;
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
                      Row(
                        children: [
                          if (member.memberCode != null) ...[
                            Flexible(
                              child: Text(
                                member.memberCode!,
                                style: const TextStyle(
                                  color: GmpcColors.textSecondary,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _dueThrough == 0
                                  ? GmpcColors.infoSurface
                                  : unpaid.isEmpty
                                  ? GmpcColors.successSurface
                                  : GmpcColors.warningSurface,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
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
