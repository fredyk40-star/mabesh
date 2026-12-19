import 'package:flutter/material.dart';

import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/member_avatar.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/messaging_service.dart';
import '../members/member_profile_screen.dart';
import 'welfare_actions.dart';

/// Every active member with unpaid due months, worst first, with a one-tap
/// reminder action per row.
class ArrearsScreen extends StatefulWidget {
  const ArrearsScreen({
    super.key,
    required this.database,
    required this.year,
    required this.refresh,
  });

  final AppDatabase database;
  final int year;
  final AppRefresh refresh;

  @override
  State<ArrearsScreen> createState() => _ArrearsScreenState();
}

class _ArrearsScreenState extends State<ArrearsScreen> {
  final _dates = const LiveDateService();
  final _smsPreference = SmsPreference();

  List<Member> _members = const [];
  List<WelfarePayment> _payments = const [];
  double _monthlyAmount = 20;
  bool _smsEnabled = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
    _smsPreference.isEnabled().then((value) {
      if (mounted) setState(() => _smsEnabled = value);
    });
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.allMembers(),
      widget.database.paymentsForYear(widget.year),
      widget.database.settingForYear(widget.year),
    ]);
    if (!mounted) return;
    setState(() {
      _members = (results[0] as List<Member>)
          .where((member) => member.isActive)
          .toList();
      _payments = results[1] as List<WelfarePayment>;
      _monthlyAmount =
          (results[2] as WelfareSetting?)?.monthlyAmount ?? 20;
    });
  }

  int get _dueThrough {
    final now = _dates.now();
    if (widget.year > now.year) return 0;
    return widget.year == now.year ? now.month : 12;
  }

  List<WelfarePayment> _paymentsFor(String memberId) =>
      _payments.where((payment) => payment.memberId == memberId).toList();

  List<int> _unpaidFor(String memberId) => WelfareActions.unpaidDueMonths(
        _paymentsFor(memberId),
        month: _dueThrough,
      );

  List<Member> get _arrearsMembers {
    final list = _members.where((m) => _unpaidFor(m.id).isNotEmpty).toList()
      ..sort((a, b) => _unpaidFor(b.id).length.compareTo(_unpaidFor(a.id).length));
    return list;
  }

  WelfareActions get _actions => WelfareActions(
        database: widget.database,
        year: widget.year,
        monthlyAmount: _monthlyAmount,
        smsEnabled: _smsEnabled,
      );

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
    await _load();
    widget.refresh.notifyChanged();
  }

  Future<void> _sendReminder(Member member) async {
    setState(() => _busy = true);
    try {
      await _actions.sendReminder(
        context,
        member: member,
        payments: _paymentsFor(member.id),
        dueThrough: _dueThrough,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = _arrearsMembers;
    return Scaffold(
      backgroundColor: GmpcColors.surface,
      appBar: AppBar(
        title: const Text('Needs follow-up'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: shown.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Everyone is up to date. No arrears for this year.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: GmpcColors.textSecondary,
                    ),
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView.builder(
                  padding: const EdgeInsets.all(GmpcSizes.pagePadding),
                  itemCount: shown.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      final total = shown.fold<int>(
                        0,
                        (sum, member) => sum + _unpaidFor(member.id).length,
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          '${shown.length} member${shown.length == 1 ? '' : 's'} '
                          'in arrears  •  ${formatMoney(total * _monthlyAmount)} due',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: GmpcColors.warning,
                          ),
                        ),
                      );
                    }
                    return _tile(shown[index - 1]);
                  },
                ),
              ),
      ),
    );
  }

  Widget _tile(Member member) {
    final unpaid = _unpaidFor(member.id);
    final due = unpaid.length * _monthlyAmount;
    final hasPhone = (member.phone ?? '').trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: GmpcColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GmpcSizes.radiusCard),
          side: const BorderSide(color: GmpcColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openProfile(member),
          child: Padding(
            padding: const EdgeInsets.all(12),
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
                      const SizedBox(height: 2),
                      Text(
                        '${unpaid.length} unpaid month${unpaid.length == 1 ? '' : 's'}  •  '
                        '${formatMoney(due)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: GmpcColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasPhone)
                  IconButton(
                    tooltip: 'Send reminder',
                    onPressed: _busy ? null : () => _sendReminder(member),
                    icon: const Icon(
                      Icons.notifications_active_rounded,
                      color: GmpcColors.primary,
                    ),
                  ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: GmpcColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
