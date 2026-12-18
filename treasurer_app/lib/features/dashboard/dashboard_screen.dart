import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/sync_service.dart';
import '../members/member_registration_screen.dart';
import '../settings/account_security_screen.dart';

/// Full treasurer dashboard: member search, year switcher, 12-month payment
/// grid with atomic recording/voiding, and manual sync.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.year,
    required this.database,
    this.setting,
    this.syncService,
  });

  final int year;
  final AppDatabase database;
  final WelfareSetting? setting;
  final SyncService? syncService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  final _searchController = TextEditingController();
  final _dates = const LiveDateService();
  final _uuid = const Uuid();

  late final SyncService _syncService;
  late int _year;

  List<Member> _members = const [];
  List<WelfarePayment> _payments = const [];
  List<WelfarePayment> _priorPayments = const [];
  WelfareSetting? _setting;
  WelfareSetting? _priorSetting;
  String? _selectedMemberId;
  bool _busy = false;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _year = widget.year;
    _setting = widget.setting;
    _syncService = widget.syncService ?? SyncService(database: widget.database);
    _searchController.addListener(_onSearchChanged);
    _load();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() => _load();

  Future<void> _load() async {
    final query = _searchController.text.trim();
    final results = await Future.wait([
      query.isEmpty
          ? widget.database.allMembers()
          : widget.database.searchMembers(query),
      widget.database.paymentsForYear(_year),
      widget.database.paymentsForYear(_year - 1),
      widget.database.settingForYear(_year),
      widget.database.settingForYear(_year - 1),
    ]);
    if (!mounted) return;
    setState(() {
      _members = results[0] as List<Member>;
      _payments = results[1] as List<WelfarePayment>;
      _priorPayments = results[2] as List<WelfarePayment>;
      _setting = results[3] as WelfareSetting?;
      _priorSetting = results[4] as WelfareSetting?;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Member? get _selectedMember {
    for (final member in _members) {
      if (member.id == _selectedMemberId) return member;
    }
    return null;
  }

  double get _monthlyAmount => _setting?.monthlyAmount ?? 20;

  double get _collected => _payments
      .where((payment) => payment.status == 'paid')
      .fold<double>(0, (sum, payment) => sum + payment.amount);

  double get _annualTarget => _setting?.annualTarget ?? (_monthlyAmount * 12);

  String get _carryOverLine {
    final monthly = _priorSetting?.monthlyAmount ?? _monthlyAmount;
    final expected = monthly * 12;
    final paid = _priorPayments
        .where((payment) => payment.status == 'paid')
        .fold<double>(0, (sum, payment) => sum + payment.amount);
    final balance = expected - paid > 0 ? expected - paid : 0.0;
    final paidCount = _priorPayments
        .where((payment) => payment.status == 'paid')
        .length;

    if (_setting?.carryOverUnpaid ?? false) {
      return 'Carry-over arrears from ${_year - 1}: GH₵ '
          '${balance.toStringAsFixed(2)}';
    }
    return 'Fresh start — ${_year - 1} history kept ($paidCount paid)';
  }

  void _switchYear(int delta) {
    setState(() {
      _year += delta;
      _setting = null;
      _priorSetting = null;
    });
    _load();
  }

  Future<void> _onMonthTap(int month, WelfarePayment? payment) async {
    final member = _selectedMember;
    if (member == null) {
      _showMessage('Choose a member first.');
      return;
    }

    if (payment != null && payment.status == 'paid') {
      final reason = await showDialog<String>(
        context: context,
        builder: (_) => _VoidDialog(month: months[month - 1]),
      );
      if (reason == null || !mounted) return;
      setState(() => _busy = true);
      try {
        await widget.database.voidPayment(
          paymentId: payment.id,
          reason: reason,
          idempotencyKey: _uuid.v4(),
        );
        _showMessage('Payment voided and queued for sync.');
        await _load();
      } catch (_) {
        _showMessage('Could not void the payment. Try again.');
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }

    final amount = _monthlyAmount;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _RecordDialog(
        memberName: member.fullName,
        month: months[month - 1],
        amount: amount,
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.database.recordPayment(
        memberId: member.id,
        year: _year,
        month: month,
        amount: amount,
        idempotencyKey: _uuid.v4(),
      );
      _showMessage('GH₵ ${amount.toStringAsFixed(2)} recorded for '
          '${months[month - 1]}.');
      await _load();
    } catch (_) {
      _showMessage('Could not record the payment. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sync() async {
    if (!mounted) return;
    setState(() {
      _busy = true;
      _notice = 'Syncing…';
    });
    try {
      final result = await _syncService.syncNow();
      _notice = result.errors.isEmpty
          ? result.summary
          : '${result.summary} Issues: ${result.errors.join('; ')}';
      await _load();
    } catch (e) {
      _notice = 'Sync failed: $e';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _monthCell(int month) {
    final payment = _payments
        .where((item) => item.month == month && item.status == 'paid')
        .toList();
    final paid = payment.isNotEmpty;
    final all = _payments.where((item) => item.month == month).toList();

    return SizedBox(
      height: 64,
      child: OutlinedButton(
        onPressed: _busy ? null : () => _onMonthTap(month, paid ? payment.first : null),
        style: OutlinedButton.styleFrom(
          backgroundColor: paid ? GmpcColors.accent : GmpcColors.background,
          foregroundColor: paid ? Colors.white : GmpcColors.textPrimary,
          side: const BorderSide(color: GmpcColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(months[month - 1], style: const TextStyle(fontSize: 16)),
            if (paid)
              const Icon(Icons.check_circle, size: 18)
            else if (all.isNotEmpty)
              const Icon(Icons.undo, size: 18, color: GmpcColors.textSecondary)
            else
              const Icon(Icons.radio_button_unchecked, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _memberTile(Member member) {
    final selected = member.id == _selectedMemberId;
    final label = member.memberCode ?? 'Pending ID';
    return Card(
      color: selected ? GmpcColors.surface : GmpcColors.background,
      child: ListTile(
        minTileHeight: GmpcSizes.minTapHeight,
        leading: CircleAvatar(
          backgroundColor: GmpcColors.surface,
          child: Icon(Icons.person_outline, color: GmpcColors.primary),
        ),
        title: Text(member.fullName, style: const TextStyle(fontSize: 18)),
        subtitle: Text(
          [
            if (member.phone != null && member.phone!.isNotEmpty) member.phone!,
            if (member.groupName != null && member.groupName!.isNotEmpty)
              member.groupName!,
          ].join('  •  '),
          style: const TextStyle(fontSize: 14),
        ),
        trailing: Chip(
          label: Text(label),
          backgroundColor: member.memberCode == null
              ? GmpcColors.surface
              : GmpcColors.primary.withValues(alpha: 0.1),
        ),
        onTap: () => setState(() => _selectedMemberId = member.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedMember;
    return Scaffold(
      backgroundColor: GmpcColors.background,
      appBar: AppBar(
        title: const Text('Welfare Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Account security',
            icon: const Icon(Icons.lock_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AccountSecurityScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sync now',
            icon: const Icon(Icons.sync),
            onPressed: _busy ? null : _sync,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(GmpcSizes.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: 'Search name, phone or GMPC-0001',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: GmpcSizes.gap),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    height: GmpcSizes.minTapHeight,
                    width: 56,
                    child: IconButton(
                      onPressed: _busy ? null : () => _switchYear(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                  ),
                  Text(
                    'Welfare year $_year',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  SizedBox(
                    height: GmpcSizes.minTapHeight,
                    width: 56,
                    child: IconButton(
                      onPressed: _busy ? null : () => _switchYear(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _dates.formatDateTime(_dates.now()),
                style: const TextStyle(
                  fontSize: 16,
                  color: GmpcColors.textSecondary,
                ),
              ),
              const SizedBox(height: GmpcSizes.gap),
              Card(
                color: GmpcColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(GmpcSizes.gap),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Collected GH₵ ${_collected.toStringAsFixed(2)} '
                        '/ GH₵ ${_annualTarget.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _carryOverLine,
                        style: const TextStyle(
                          fontSize: 16,
                          color: GmpcColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_notice != null) ...[
                const SizedBox(height: 8),
                Text(
                  _notice!,
                  style: const TextStyle(
                    fontSize: 15,
                    color: GmpcColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                selected == null
                    ? 'Choose a member, then tap a month'
                    : 'Payments for ${selected.fullName}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: GmpcSizes.gap),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (var month = 1; month <= 12; month++) _monthCell(month),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Members (${_members.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MemberRegistrationScreen(
                            database: widget.database,
                          ),
                        ),
                      );
                      _load();
                    },
                    icon: const Icon(Icons.person_add_alt),
                    label: const Text('Add Member'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final member in _members) _memberTile(member),
              if (_members.isEmpty)
                const Text(
                  'No members yet. Add the first member to begin.',
                  style: TextStyle(
                    fontSize: 18,
                    color: GmpcColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordDialog extends StatelessWidget {
  const _RecordDialog({
    required this.memberName,
    required this.month,
    required this.amount,
  });

  final String memberName;
  final String month;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Record payment'),
      content: Text(
        'Record GH₵ ${amount.toStringAsFixed(2)} for $memberName — $month?',
        style: const TextStyle(fontSize: 18),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Record'),
        ),
      ],
    );
  }
}

class _VoidDialog extends StatefulWidget {
  const _VoidDialog({required this.month});

  final String month;

  @override
  State<_VoidDialog> createState() => _VoidDialogState();
}

class _VoidDialogState extends State<_VoidDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Void ${widget.month} payment'),
      content: TextField(
        controller: _reasonController,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Reason for voiding'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final reason = _reasonController.text.trim();
            if (reason.isEmpty) return;
            Navigator.pop(context, reason);
          },
          child: const Text('Void'),
        ),
      ],
    );
  }
}
