import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/member_avatar.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../welfare/welfare_actions.dart';

/// Auto-sliding carousel of the most recent welfare payments.
///
/// Keeps the dashboard compact: one card is shown at a time with the next
/// card peeking in from the side, a soft scale/fade transition, swipe and
/// tappable dots, tap-through to the member profile, and a pause control.
/// Auto-play pauses while the user touches the carousel, when the dashboard
/// tab is hidden, when the app is in the background, or when the device asks
/// for reduced motion.
class RecentPaymentsCarousel extends StatefulWidget {
  const RecentPaymentsCarousel({
    super.key,
    required this.payments,
    required this.membersById,
    required this.year,
    required this.dates,
    required this.onOpenMember,
    this.active = true,
    this.maxItems = 8,
  });

  /// Paid payments for the selected welfare year, newest first.
  final List<WelfarePayment> payments;
  final Map<String, Member> membersById;
  final int year;
  final LiveDateService dates;
  final ValueChanged<Member> onOpenMember;

  /// False while another bottom tab is showing.
  final bool active;

  /// How many payments are available to swipe through.
  final int maxItems;

  @override
  State<RecentPaymentsCarousel> createState() => _RecentPaymentsCarouselState();
}

class _RecentPaymentsCarouselState extends State<RecentPaymentsCarousel>
    with WidgetsBindingObserver {
  static const _slideDuration = Duration(milliseconds: 600);
  static const _slideInterval = Duration(milliseconds: 4500);

  late final PageController _controller;
  Timer? _timer;
  int _index = 0;
  bool _userTouching = false;
  bool _appActive = true;
  bool _autoPlay = true;
  bool _reduceMotion = false;

  List<WelfarePayment> get _items => widget.payments.length <= widget.maxItems
      ? widget.payments
      : widget.payments.sublist(0, widget.maxItems);

  int _basePage(int count) => count <= 1 ? 0 : count * 1000;

  String _signature(List<WelfarePayment> items) =>
      items.map((payment) => payment.id).join('|');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = PageController(
      viewportFraction: 0.9,
      initialPage: _basePage(_items.length),
    );
    _restartTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce != _reduceMotion) {
      _reduceMotion = reduce;
      _restartTimer();
    }
  }

  @override
  void didUpdateWidget(covariant RecentPaymentsCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldSignature = _signature(
      oldWidget.payments.length <= oldWidget.maxItems
          ? oldWidget.payments
          : oldWidget.payments.sublist(0, oldWidget.maxItems),
    );
    final newSignature = _signature(_items);
    if (oldSignature != newSignature || oldWidget.year != widget.year) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controller.hasClients) return;
        final count = _items.length;
        _controller.jumpToPage(_basePage(count));
        if (_index != 0) setState(() => _index = 0);
        _restartTimer();
      });
    } else if (oldWidget.active != widget.active) {
      _restartTimer();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (active == _appActive) return;
    _appActive = active;
    _restartTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (!mounted) return;
    final count = _items.length;
    if (!widget.active ||
        !_autoPlay ||
        _userTouching ||
        !_appActive ||
        _reduceMotion ||
        count <= 1) {
      return;
    }
    _timer = Timer.periodic(_slideInterval, (_) {
      if (!mounted || !_controller.hasClients) return;
      _controller.nextPage(
        duration: _slideDuration,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _onTouchStart(PointerDownEvent _) {
    if (_userTouching) return;
    _userTouching = true;
    _timer?.cancel();
  }

  void _onTouchEnd(PointerEvent _) {
    if (!_userTouching) return;
    _userTouching = false;
    _restartTimer();
  }

  void _goTo(int target) {
    final count = _items.length;
    if (count <= 1 || !_controller.hasClients) return;
    final currentPage = (_controller.page ?? _controller.initialPage.toDouble())
        .round();
    final currentLogical = currentPage % count;
    var delta = target - currentLogical;
    if (delta > count / 2) delta -= count;
    if (delta < -count / 2) delta += count;
    if (delta == 0) return;
    _controller.animateToPage(
      currentPage + delta,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
    _restartTimer();
  }

  void _toggleAutoPlay() {
    setState(() => _autoPlay = !_autoPlay);
    _restartTimer();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final count = items.length;
    final dateFormat = DateFormat('d MMM yyyy');
    final fontScale = MediaQuery.textScalerOf(
      context,
    ).scale(1.0).clamp(1.0, 1.5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 136.0 * fontScale,
          child: Listener(
            onPointerDown: _onTouchStart,
            onPointerUp: _onTouchEnd,
            onPointerCancel: _onTouchEnd,
            child: PageView.builder(
              controller: _controller,
              itemCount: count > 1 ? null : count,
              physics: count > 1
                  ? const PageScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              onPageChanged: (page) {
                final logical = page % count;
                if (logical != _index) setState(() => _index = logical);
              },
              itemBuilder: (context, pageIndex) {
                final logical = count == 0 ? 0 : pageIndex % count;
                final payment = items[logical];
                final member = widget.membersById[payment.memberId];
                final card = _PaymentSlide(
                  payment: payment,
                  member: member,
                  year: widget.year,
                  monthLabel: monthLabels[payment.month - 1],
                  dateLabel: dateFormat.format(payment.paidAt),
                  isLatest: logical == 0,
                  onTap: member == null
                      ? null
                      : () => widget.onOpenMember(member),
                );
                return AnimatedBuilder(
                  animation: _controller,
                  child: card,
                  builder: (context, child) {
                    var delta = 0.0;
                    if (_controller.hasClients) {
                      final page = _controller.page ?? pageIndex.toDouble();
                      delta = (page - pageIndex).abs().clamp(0.0, 1.0);
                    }
                    return Transform.scale(
                      scale: 1.0 - 0.07 * delta,
                      child: Opacity(opacity: 1.0 - 0.35 * delta, child: child),
                    );
                  },
                );
              },
            ),
          ),
        ),
        if (count > 1) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const SizedBox(width: 32),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < count; i++)
                      Semantics(
                        button: true,
                        label: 'Payment ${i + 1} of $count',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _goTo(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              width: i == _index ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _index
                                    ? GmpcColors.primary
                                    : GmpcColors.border,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                width: 32,
                child: IconButton(
                  tooltip: _autoPlay ? 'Pause slideshow' : 'Play slideshow',
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  iconSize: 20,
                  color: GmpcColors.textSecondary,
                  onPressed: _toggleAutoPlay,
                  icon: Icon(
                    _autoPlay
                        ? Icons.pause_circle_outline_rounded
                        : Icons.play_circle_outline_rounded,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PaymentSlide extends StatelessWidget {
  const _PaymentSlide({
    required this.payment,
    required this.member,
    required this.year,
    required this.monthLabel,
    required this.dateLabel,
    required this.isLatest,
    required this.onTap,
  });

  final WelfarePayment payment;
  final Member? member;
  final int year;
  final String monthLabel;
  final String dateLabel;
  final bool isLatest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final note = payment.note?.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                GmpcColors.successSurface.withValues(alpha: 0.7),
                GmpcColors.background,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: GmpcColors.success.withValues(alpha: 0.18),
            ),
            boxShadow: const [
              BoxShadow(
                color: GmpcColors.shadow,
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  MemberAvatar(
                    name: member?.fullName ?? 'Unknown member',
                    photoPath: member?.photoPath,
                    photoUrl: member?.photoUrl,
                    radius: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member?.fullName ?? 'Unknown member',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: GmpcColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text.rich(
                          TextSpan(
                            children: [
                              if (isLatest)
                                const TextSpan(
                                  text: 'Latest  •  ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: GmpcColors.success,
                                  ),
                                ),
                              TextSpan(
                                text: '$monthLabel $year  •  $dateLabel',
                              ),
                            ],
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            color: GmpcColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (note != null && note.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.sticky_note_2_outlined,
                                size: 13,
                                color: GmpcColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  note,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: GmpcColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatMoney(payment.amount),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: GmpcColors.success,
                          ),
                        ),
                      ),
                      if (onTap != null) ...[
                        const SizedBox(height: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: GmpcColors.textSecondary,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
