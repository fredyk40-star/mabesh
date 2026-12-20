import 'package:flutter/material.dart';

import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/year_switcher.dart';
import '../../data/local/app_database.dart';
import 'member_approval.dart';
import 'member_management_screen.dart';
import 'member_profile_screen.dart';
import 'member_registration_screen.dart';
import '../notifications/notification_bell.dart';

/// Members tab: searchable, filterable directory. Tap a member to open their
/// profile with payment history.
class MembersScreen extends StatefulWidget {
  const MembersScreen({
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
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final _searchController = TextEditingController();

  List<Member> _members = const [];
  List<WelfarePayment> _payments = const [];
  final Set<String> _selectedIds = {};
  String _filter = 'all';
  String _sort = 'name';
  bool _bulkBusy = false;

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_onRefresh);
    _searchController.addListener(_onSearchChanged);
    _load();
  }

  void _onSearchChanged() {
    setState(() {
      if (_selectedIds.isNotEmpty) _selectedIds.clear();
    });
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_onRefresh);
    _searchController.dispose();
    super.dispose();
  }

  void _onRefresh() => _load();

  @override
  void didUpdateWidget(MembersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year) _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.allMembers(),
      widget.database.paymentsForYear(widget.year),
    ]);
    if (!mounted) return;
    final members = results[0] as List<Member>;
    setState(() {
      _members = members;
      _payments = results[1] as List<WelfarePayment>;
      final pendingIds = members
          .where((m) => m.isActive && m.status == 'pending')
          .map((m) => m.id)
          .toSet();
      _selectedIds.removeWhere((id) => !pendingIds.contains(id));
    });
  }

  List<Member> _byFilter(String filter) {
    switch (filter) {
      case 'active':
        return _members
            .where((m) => m.isActive && m.status == 'active')
            .toList();
      case 'pending':
        return _members
            .where((m) => m.isActive && m.status == 'pending')
            .toList();
      case 'archived':
        return _members.where((m) => !m.isActive).toList();
      default:
        return _members.where((m) => m.isActive).toList();
    }
  }

  List<Member> get _shown {
    final query = _searchController.text.trim().toLowerCase();
    final list = _byFilter(_filter).where((member) {
      if (query.isEmpty) return true;
      return member.fullName.toLowerCase().contains(query) ||
          (member.phone ?? '').toLowerCase().contains(query) ||
          (member.memberCode ?? '').toLowerCase().contains(query) ||
          (member.groupName ?? '').toLowerCase().contains(query);
    }).toList();
    switch (_sort) {
      case 'unpaid':
        list.sort((a, b) {
          final byUnpaid = _unpaidFor(b.id).compareTo(_unpaidFor(a.id));
          return byUnpaid != 0
              ? byUnpaid
              : a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase());
        });
      case 'recent':
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      default:
        list.sort(
          (a, b) =>
              a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
        );
    }
    return list;
  }

  String get _sortLabel {
    switch (_sort) {
      case 'unpaid':
        return 'Most unpaid';
      case 'recent':
        return 'Newest';
      default:
        return 'Name';
    }
  }

  int _unpaidFor(String memberId) {
    final now = DateTime.now();
    final dueThrough = widget.year > now.year
        ? 0
        : (widget.year == now.year ? now.month : 12);
    if (dueThrough == 0) return 0;
    final paid = _payments
        .where((p) => p.memberId == memberId && p.status == 'paid')
        .map((p) => p.month)
        .toSet();
    return [
      for (var m = 1; m <= dueThrough; m++)
        if (!paid.contains(m)) m,
    ].length;
  }

  int _paidMonthsFor(String memberId) => _payments
      .where(
        (payment) => payment.memberId == memberId && payment.status == 'paid',
      )
      .length;

  double _paidAmountFor(String memberId) => _payments
      .where(
        (payment) => payment.memberId == memberId && payment.status == 'paid',
      )
      .fold<double>(0, (sum, payment) => sum + payment.amount);

  Future<void> _openProfile(Member member) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemberProfileScreen(
          database: widget.database,
          memberId: member.id,
          year: widget.year,
          refresh: widget.refresh,
        ),
      ),
    );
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

  Future<void> _manageMembers() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemberManagementScreen(database: widget.database),
      ),
    );
    widget.refresh.notifyChanged();
  }

  void _toggleSelected(String id) {
    setState(() {
      if (!_selectedIds.add(id)) _selectedIds.remove(id);
    });
  }

  void _setAllSelected(List<Member> members, bool select) {
    setState(() {
      final ids = members.map((m) => m.id);
      if (select) {
        _selectedIds.addAll(ids);
      } else {
        _selectedIds.removeAll(ids);
      }
    });
  }

  Future<void> _approve(List<Member> members) async {
    if (members.isEmpty || _bulkBusy) return;
    setState(() => _bulkBusy = true);
    try {
      final changed = await confirmAndApproveMembers(
        context,
        widget.database,
        members,
      );
      if (changed && mounted) {
        setState(() => _selectedIds.removeAll(members.map((m) => m.id)));
        await _load();
        widget.refresh.notifyChanged();
      }
    } finally {
      if (mounted) setState(() => _bulkBusy = false);
    }
  }

  Future<void> _reject(List<Member> members) async {
    if (members.isEmpty || _bulkBusy) return;
    setState(() => _bulkBusy = true);
    try {
      final changed = await confirmAndRejectMembers(
        context,
        widget.database,
        members,
      );
      if (changed && mounted) {
        setState(() => _selectedIds.removeAll(members.map((m) => m.id)));
        await _load();
        widget.refresh.notifyChanged();
      }
    } finally {
      if (mounted) setState(() => _bulkBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    final pending = _byFilter('pending').length;
    final active = _byFilter('active').length;
    final archived = _byFilter('archived').length;
    final all = _byFilter('all').length;
    final selectedPending = _filter == 'pending'
        ? shown.where((m) => _selectedIds.contains(m.id)).toList()
        : const <Member>[];

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            _header(active, pending),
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
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search name, phone, group or GMPC code',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _chip('all', 'All', all),
                              const SizedBox(width: 8),
                              _chip('pending', 'Pending', pending),
                              const SizedBox(width: 8),
                              _chip('active', 'Approved', active),
                              const SizedBox(width: 8),
                              _chip('archived', 'Archived', archived),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        initialValue: _sort,
                        tooltip: 'Sort members',
                        onSelected: (value) => setState(() => _sort = value),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'name',
                            child: Text('Name (A–Z)'),
                          ),
                          PopupMenuItem(
                            value: 'unpaid',
                            child: Text('Most unpaid first'),
                          ),
                          PopupMenuItem(
                            value: 'recent',
                            child: Text('Recently added first'),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: GmpcColors.background,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: GmpcColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.sort_rounded,
                                size: 18,
                                color: GmpcColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _sortLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: GmpcColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_filter == 'pending' && shown.isNotEmpty) ...[
                    PendingBulkBar(
                      total: shown.length,
                      selectedCount: selectedPending.length,
                      allSelected: selectedPending.length == shown.length,
                      busy: _bulkBusy,
                      onSelectAll: (value) => _setAllSelected(shown, value),
                      onClear: () => setState(
                        () => _selectedIds.removeAll(shown.map((m) => m.id)),
                      ),
                      onApprove: () => _approve(selectedPending),
                      onReject: () => _reject(selectedPending),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (shown.isEmpty)
                    _empty(
                      _filter == 'pending'
                          ? 'No pending registrations.'
                          : 'No members found.',
                    )
                  else
                    for (final member in shown)
                      _memberTile(
                        member,
                        selectable:
                            _filter == 'pending' &&
                            member.isActive &&
                            member.status == 'pending',
                        selected: _selectedIds.contains(member.id),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(int active, int pending) {
    return GmpcPageHeader(
      title: 'Members',
      subtitle: '$active active  •  $pending pending approval',
      actions: [
        NotificationBell(
          database: widget.database,
          year: widget.year,
          refresh: widget.refresh,
        ),
        IconButton(
          tooltip: 'Manage members',
          color: Colors.white,
          icon: const Icon(Icons.tune_rounded),
          onPressed: _manageMembers,
        ),
        const SizedBox(width: 4),
        FilledButton.icon(
          onPressed: _addMember,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: GmpcColors.primaryDark,
            minimumSize: const Size(0, 42),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
          label: const Text('Add'),
        ),
      ],
      child: Align(
        alignment: Alignment.centerRight,
        child: YearSwitcher(year: widget.year, onChanged: widget.onYearChange),
      ),
    );
  }

  Widget _chip(String value, String label, int count) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: selected,
      onSelected: (_) => setState(() {
        _filter = value;
        _selectedIds.clear();
      }),
      showCheckmark: false,
      selectedColor: GmpcColors.primary,
      backgroundColor: GmpcColors.background,
      side: BorderSide(
        color: selected ? GmpcColors.primary : GmpcColors.border,
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : GmpcColors.textSecondary,
      ),
    );
  }

  Widget _memberTile(
    Member member, {
    required bool selectable,
    required bool selected,
  }) {
    final label = member.memberCode ?? 'Pending ID';
    final pending = member.isActive && member.status == 'pending';
    final archived = !member.isActive;
    final paid = _paidMonthsFor(member.id);
    final amount = _paidAmountFor(member.id);

    final String statusLabel;
    final Color statusColor;
    final Color statusBackground;
    if (archived) {
      statusLabel = 'Archived';
      statusColor = GmpcColors.textSecondary;
      statusBackground = GmpcColors.surface;
    } else if (pending) {
      statusLabel = 'Pending';
      statusColor = GmpcColors.warning;
      statusBackground = GmpcColors.warningSurface;
    } else {
      statusLabel = 'Active';
      statusColor = GmpcColors.success;
      statusBackground = GmpcColors.successSurface;
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            MemberAvatar(
              name: member.fullName,
              photoPath: member.photoPath,
              photoUrl: member.photoUrl,
              radius: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.fullName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      label,
                      if (member.groupName != null &&
                          member.groupName!.isNotEmpty)
                        member.groupName!,
                      if (member.phone != null && member.phone!.isNotEmpty)
                        member.phone!,
                    ].join('  •  '),
                    style: const TextStyle(
                      fontSize: 13,
                      color: GmpcColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: statusBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
        if (pending) ...[
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 15,
                color: GmpcColors.warning,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Payments locked until approved',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: GmpcColors.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          PendingDecisionButtons(
            busy: _bulkBusy,
            onApprove: () => _approve([member]),
            onReject: () => _reject([member]),
          ),
        ] else if (!archived) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: paid / 12,
                    minHeight: 7,
                    backgroundColor: GmpcColors.border,
                    color: paid == 12 ? GmpcColors.success : GmpcColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$paid/12  •  ${formatMoney(amount, decimals: 0)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: GmpcColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: GmpcColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? GmpcColors.primary : GmpcColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openProfile(member),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selectable)
                  Padding(
                    padding: const EdgeInsets.only(right: 4, top: 8),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Checkbox(
                        value: selected,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (_) => _toggleSelected(member.id),
                      ),
                    ),
                  ),
                Expanded(child: content),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(22),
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
