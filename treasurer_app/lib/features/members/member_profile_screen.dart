import 'package:flutter/material.dart';

import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/member_validation.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/member_avatar.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/messaging_service.dart';
import '../reports/report_service.dart';
import '../welfare/welfare_actions.dart';
import 'member_approval.dart';
import 'member_management_screen.dart';

/// Full profile of one member: details, payment summary, 12-month grid and
/// payment history. Months can be recorded or voided from here too.
class MemberProfileScreen extends StatefulWidget {
  const MemberProfileScreen({
    super.key,
    required this.database,
    required this.memberId,
    required this.year,
    required this.refresh,
  });

  final AppDatabase database;
  final String memberId;
  final int year;
  final AppRefresh refresh;

  @override
  State<MemberProfileScreen> createState() => _MemberProfileScreenState();
}

class _MemberProfileScreenState extends State<MemberProfileScreen> {
  final _dates = const LiveDateService();
  final _smsPreference = SmsPreference();

  Member? _member;
  List<WelfarePayment> _payments = const [];
  WelfareSetting? _setting;
  bool _busy = false;
  bool _smsEnabled = true;

  @override
  void initState() {
    super.initState();
    _load();
    _loadSmsPreference();
  }

  Future<void> _loadSmsPreference() async {
    final enabled = await _smsPreference.isEnabled();
    if (mounted) setState(() => _smsEnabled = enabled);
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.memberById(widget.memberId),
      widget.database.paymentsForMemberYear(widget.memberId, widget.year),
      widget.database.settingForYear(widget.year),
    ]);
    if (!mounted) return;
    setState(() {
      _member = results[0] as Member?;
      _payments = results[1] as List<WelfarePayment>;
      _setting = results[2] as WelfareSetting?;
    });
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

  List<WelfarePayment> get _paidPayments =>
      _payments.where((payment) => payment.status == 'paid').toList();

  double get _paidTotal =>
      _paidPayments.fold<double>(0, (sum, payment) => sum + payment.amount);

  List<int> get _unpaidDue {
    final member = _member;
    if (member == null || !member.isActive || member.status != 'active') {
      return const [];
    }
    return WelfareActions.unpaidDueMonths(_payments, month: _dueThrough);
  }

  WelfareActions get _actions => WelfareActions(
    database: widget.database,
    year: widget.year,
    monthlyAmount: _monthlyAmount,
    smsEnabled: _smsEnabled,
  );

  Future<void> _edit() async {
    final member = _member;
    if (member == null) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            MemberEditScreen(database: widget.database, member: member),
      ),
    );
    await _load();
    if (saved == true) widget.refresh.notifyChanged();
  }

  Future<void> _approveMember(Member member) async {
    if (_busy) return;
    final changed = await confirmAndApproveMembers(context, widget.database, [
      member,
    ]);
    if (changed) {
      await _load();
      widget.refresh.notifyChanged();
    }
  }

  Future<void> _rejectMember(Member member) async {
    if (_busy) return;
    final changed = await confirmAndRejectMembers(context, widget.database, [
      member,
    ]);
    if (changed) {
      widget.refresh.notifyChanged();
      if (mounted) Navigator.of(context).maybePop();
    }
  }

  Future<void> _exportStatement() async {
    final member = _member;
    if (member == null) return;
    setState(() => _busy = true);
    try {
      final path = await ReportService.exportMemberStatementCsv(
        member: member,
        year: widget.year,
        payments: _payments,
      );
      if (mounted) {
        WelfareActions.message(context, 'Statement saved: $path');
      }
    } catch (_) {
      if (mounted) {
        WelfareActions.message(context, 'Could not export the statement.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onMonthTap(int month, WelfarePayment? payment) async {
    final member = _member;
    if (member == null) return;
    if (!member.isActive || member.status != 'active') {
      WelfareActions.message(
        context,
        member.isActive
            ? 'Approve ${member.fullName} before recording welfare payments.'
            : '${member.fullName} is archived. Restore them before recording payments.',
      );
      return;
    }
    if (_isFutureMonth(month)) {
      WelfareActions.message(
        context,
        '${monthLabels[month - 1]} ${widget.year} has not started yet.',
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
    final member = _member;
    return Scaffold(
      backgroundColor: GmpcColors.surface,
      appBar: AppBar(
        title: const Text('Member Profile'),
        centerTitle: true,
        backgroundColor: GmpcColors.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          if (member != null)
            IconButton(
              tooltip: 'Edit member',
              onPressed: _busy ? null : _edit,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: member == null
          ? const Center(
              child: Text(
                'Member not found.',
                style: TextStyle(fontSize: 16, color: GmpcColors.textSecondary),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 28),
              children: [
                _profileHeader(member),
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
                      _actionRow(member),
                      const SizedBox(height: 16),
                      _statsRow(),
                      const SizedBox(height: 22),
                      _sectionTitle('Profile details'),
                      const SizedBox(height: 10),
                      _detailsCard(member),
                      const SizedBox(height: 22),
                      _sectionTitle('Welfare ${widget.year} payments'),
                      const SizedBox(height: 10),
                      _monthGrid(),
                      const SizedBox(height: 8),
                      if (member.isActive && member.status == 'pending')
                        Text(
                          'Pending approval — approve this member before '
                          'recording welfare payments.',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: GmpcColors.warning,
                          ),
                        )
                      else if (!member.isActive)
                        const Text(
                          'Archived member — restore before recording payments.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: GmpcColors.textSecondary,
                          ),
                        )
                      else
                        Text(
                          _isFutureYear
                              ? 'This year has not started yet.'
                              : 'Tap an open month to record. Tap a green month to void.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: GmpcColors.textSecondary,
                          ),
                        ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(child: _sectionTitle('Payment history')),
                          TextButton.icon(
                            onPressed: _busy || _payments.isEmpty
                                ? null
                                : _exportStatement,
                            icon: const Icon(Icons.download_rounded, size: 18),
                            label: const Text('Export CSV'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (_payments.isEmpty)
                        _emptyCard('No payments recorded for ${widget.year}.')
                      else
                        ..._historyTiles(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _profileHeader(Member member) {
    final pending = member.isActive && member.status == 'pending';
    final archived = !member.isActive;
    final statusLabel = archived
        ? 'Archived'
        : pending
        ? 'Pending approval'
        : 'Active member';
    final statusColor = archived
        ? Colors.white70
        : pending
        ? const Color(0xFFFDE68A)
        : const Color(0xFFBBF7D0);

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
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(GmpcSizes.radiusHeader),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: MemberAvatar(
                  name: member.fullName,
                  photoPath: member.photoPath,
                  photoUrl: member.photoUrl,
                  radius: 36,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      member.memberCode ?? 'Pending ID',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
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
              ),
            ],
          ),
          const SizedBox(height: 16),
          if ((member.phone ?? '').isNotEmpty)
            _headerInfo(Icons.phone_outlined, member.phone!),
          if ((member.groupName ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            _headerInfo(Icons.groups_outlined, member.groupName!),
          ],
        ],
      ),
    );
  }

  Widget _headerInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 17, color: Color(0xFFE8F0FE)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
      ],
    );
  }

  Widget _actionRow(Member member) {
    if (member.isActive && member.status == 'pending') {
      return SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : () => _approveMember(member),
                style: FilledButton.styleFrom(
                  backgroundColor: GmpcColors.success,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.verified_outlined, size: 20),
                label: const Text('Approve'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _rejectMember(member),
                style: OutlinedButton.styleFrom(
                  foregroundColor: GmpcColors.error,
                  side: const BorderSide(color: GmpcColors.error),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.block_rounded, size: 20),
                label: const Text('Reject'),
              ),
            ),
          ],
        ),
      );
    }
    final hasPhone = (member.phone ?? '').trim().isNotEmpty;
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: (_busy || _unpaidDue.isEmpty || !hasPhone)
                  ? null
                  : () => _actions.sendReminder(
                      context,
                      member: member,
                      payments: _payments,
                      dueThrough: _dueThrough,
                    ),
              style: FilledButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.notifications_active_outlined, size: 20),
              label: const Text('Send reminder'),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _edit,
              style: OutlinedButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.edit_outlined, size: 20),
              label: const Text('Edit member'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statsRow() {
    final paidMonths = _paidPayments.length;
    final unpaidTotal = _unpaidDue.length * _monthlyAmount;
    return Row(
      children: [
        Expanded(
          child: _statTile(
            'Paid',
            formatMoney(_paidTotal, decimals: 0),
            GmpcColors.success,
            GmpcColors.successSurface,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statTile(
            'Months',
            '$paidMonths/12',
            GmpcColors.primary,
            GmpcColors.infoSurface,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statTile(
            'Unpaid',
            formatMoney(unpaidTotal, decimals: 0),
            unpaidTotal > 0 ? GmpcColors.warning : GmpcColors.textSecondary,
            unpaidTotal > 0 ? GmpcColors.warningSurface : GmpcColors.surface,
          ),
        ),
      ],
    );
  }

  Widget _statTile(String label, String value, Color color, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: GmpcColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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

  String _joined(List<String?> values) => values
      .whereType<String>()
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .join('  •  ');

  Widget _detailsCard(Member member) {
    final rows = <Widget>[];

    void add(IconData icon, String label, String? value) {
      final text = (value ?? '').trim();
      if (text.isEmpty) return;
      if (rows.isNotEmpty) rows.add(const Divider(height: 18));
      rows.add(_detailRow(icon, label, text));
    }

    add(Icons.email_outlined, 'Email', member.email);
    add(Icons.wc_outlined, 'Gender', member.gender);
    final dob = member.dateOfBirth;
    if (dob != null) {
      add(
        Icons.cake_outlined,
        'Date of birth',
        '${formatMemberDate(dob)}  •  ${ageFromDate(dob)} years',
      );
    }
    add(Icons.home_outlined, 'Residential address', member.residentialAddress);
    add(
      Icons.contact_emergency_outlined,
      'Emergency contact',
      _joined([member.emergencyContactName, member.emergencyContactPhone]),
    );
    final start = member.membershipStartDate;
    if (start != null) {
      add(
        Icons.event_available_outlined,
        'Membership start date',
        formatMemberDate(start),
      );
    }
    add(Icons.work_outline, 'Occupation', member.occupation);
    add(Icons.favorite_border, 'Marital status', member.maritalStatus);
    add(
      Icons.family_restroom_outlined,
      'Next-of-kin',
      _joined([member.nextOfKinName, member.nextOfKinPhone]),
    );
    add(Icons.badge_outlined, 'National ID', member.nationalId);
    add(
      Icons.card_membership_outlined,
      'Membership type',
      membershipTypeLabel(member.membershipType),
    );
    final consentAt = member.consentAt;
    add(
      Icons.verified_user_outlined,
      'Consent to photo, phone and welfare records',
      member.consentGiven
          ? (consentAt == null
                ? 'Given'
                : 'Given on ${formatMemberDate(consentAt)}')
          : 'Not recorded',
    );
    add(Icons.lock_outline, 'Treasurer notes', member.treasurerNotes);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(children: rows),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: GmpcColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: GmpcColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: GmpcColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _monthGrid() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.95,
      children: [for (var month = 1; month <= 12; month++) _monthCell(month)],
    );
  }

  Widget _monthCell(int month) {
    final future = _isFutureMonth(month);
    final paidPayments = _payments
        .where((p) => p.month == month && p.status == 'paid')
        .toList();
    final anyPayments = _payments.where((p) => p.month == month).toList();
    final paid = paidPayments.isNotEmpty;
    final voided = !paid && anyPayments.isNotEmpty;
    final current = _member;
    final locked =
        current != null && (!current.isActive || current.status != 'active');

    final Color background;
    final Color foreground;
    final Color borderColor;
    final IconData icon;
    if (future) {
      background = GmpcColors.background;
      foreground = GmpcColors.textSecondary.withValues(alpha: 0.55);
      borderColor = GmpcColors.border;
      icon = Icons.lock_clock_rounded;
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
    } else if (locked) {
      background = GmpcColors.surface;
      foreground = GmpcColors.textSecondary.withValues(alpha: 0.55);
      borderColor = GmpcColors.border;
      icon = Icons.lock_rounded;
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
          onTap: (_busy || future || locked)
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

  List<Widget> _historyTiles() {
    final sorted = [..._payments]..sort((a, b) => b.month.compareTo(a.month));
    return [for (final payment in sorted) _historyTile(payment)];
  }

  Widget _historyTile(WelfarePayment payment) {
    final paid = payment.status == 'paid';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: paid ? GmpcColors.successSurface : GmpcColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              paid ? Icons.check_rounded : Icons.undo_rounded,
              color: paid ? GmpcColors.success : GmpcColors.textSecondary,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${monthLabels[payment.month - 1]} ${widget.year}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  paid
                      ? _dates.formatDate(payment.paidAt)
                      : 'Voided${(payment.voidReason ?? '').isEmpty ? '' : ' — ${payment.voidReason}'}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: GmpcColors.textSecondary,
                  ),
                ),
                if ((payment.note ?? '').isNotEmpty)
                  Text(
                    'Note: ${payment.note}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: GmpcColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            formatMoney(payment.amount),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: paid ? GmpcColors.success : GmpcColors.textSecondary,
            ),
          ),
        ],
      ),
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
