import 'package:flutter/material.dart';

import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';
import '../../data/services/sync_service.dart';
import '../../data/services/sync_status_store.dart';
import '../members/member_management_screen.dart';
import '../settings/welfare_setup_screen.dart';
import '../welfare/arrears_screen.dart';
import 'notification_service.dart';

class NotificationBell extends StatefulWidget {
  const NotificationBell({
    super.key,
    required this.database,
    required this.year,
    required this.refresh,
    this.color = Colors.white,
  });

  final AppDatabase database;
  final int year;
  final AppRefresh refresh;
  final Color color;

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  late final NotificationService _service;
  NotificationSummary _summary = NotificationSummary.empty;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _service = NotificationService(database: widget.database);
    widget.refresh.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(covariant NotificationBell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year ||
        oldWidget.database != widget.database) {
      _load();
    }
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading) return;
    _loading = true;
    try {
      final summary = await _service.load(widget.year);
      if (!mounted) return;
      setState(() => _summary = summary);
    } finally {
      _loading = false;
    }
  }

  Future<void> _openSheet() async {
    await _load();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD7E1EE),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: GmpcColors.textPrimary,
                        ),
                      ),
                    ),
                    if (_summary.badgeCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: GmpcColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${_summary.badgeCount} action${_summary.badgeCount == 1 ? '' : 's'}',
                          style: const TextStyle(
                            color: GmpcColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _summary.items
                          .map((item) => _tile(sheetContext, item))
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    await _load();
  }

  Widget _tile(BuildContext sheetContext, AppNotification item) {
    final style = _style(item.kind);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: GmpcColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: GmpcColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: item.actionable
              ? () {
                  Navigator.of(sheetContext).pop();
                  _handle(item);
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: style.bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(style.icon, color: style.fg, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: GmpcColors.textPrimary,
                              ),
                            ),
                          ),
                          if (item.count > 0)
                            Text(
                              '${item.count}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: style.fg,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.message,
                        style: const TextStyle(
                          fontSize: 13,
                          color: GmpcColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.actionable) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: GmpcColors.textSecondary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  _NotifStyle _style(NotificationKind kind) {
    switch (kind) {
      case NotificationKind.pendingMembers:
        return const _NotifStyle(
          icon: Icons.how_to_reg_outlined,
          fg: Color(0xFFB45309),
          bg: Color(0xFFFFF7ED),
        );
      case NotificationKind.arrears:
        return const _NotifStyle(
          icon: Icons.notifications_active_outlined,
          fg: GmpcColors.error,
          bg: Color(0xFFFEECEC),
        );
      case NotificationKind.notConfigured:
        return const _NotifStyle(
          icon: Icons.settings_suggest_outlined,
          fg: GmpcColors.primary,
          bg: Color(0xFFEAF1FB),
        );
      case NotificationKind.pendingSync:
        return const _NotifStyle(
          icon: Icons.sync_problem_outlined,
          fg: GmpcColors.accent,
          bg: Color(0xFFEAF4FF),
        );
      case NotificationKind.upToDate:
        return const _NotifStyle(
          icon: Icons.check_circle_outline_rounded,
          fg: GmpcColors.success,
          bg: Color(0xFFECF8F1),
        );
    }
  }

  Future<void> _handle(AppNotification item) async {
    if (!mounted) return;
    switch (item.kind) {
      case NotificationKind.pendingMembers:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MemberManagementScreen(database: widget.database),
          ),
        );
        widget.refresh.notifyChanged();
        break;
      case NotificationKind.arrears:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ArrearsScreen(
              database: widget.database,
              year: widget.year,
              refresh: widget.refresh,
            ),
          ),
        );
        widget.refresh.notifyChanged();
        break;
      case NotificationKind.notConfigured:
        final existing = await widget.database.settingForYear(widget.year);
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => WelfareSetupScreen(
              year: widget.year,
              database: widget.database,
              existing: existing,
            ),
          ),
        );
        widget.refresh.notifyChanged();
        break;
      case NotificationKind.pendingSync:
        final messenger = ScaffoldMessenger.of(context);
        final result = await SyncService(database: widget.database).syncNow();
        if (result.errors.isEmpty && result.failed == 0) {
          await const SyncStatusStore().markSynced();
        }
        if (!mounted) return;
        final text = result.errors.isEmpty
            ? result.summary
            : '${result.summary} Issues: ${result.errors.join('; ')}';
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
        widget.refresh.notifyChanged();
        break;
      case NotificationKind.upToDate:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _summary.badgeCount;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: _openSheet,
          icon: Icon(Icons.notifications_none_rounded, color: widget.color),
        ),
        if (count > 0)
          Positioned(
            right: 6,
            top: 6,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  count > 9 ? '9+' : '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NotifStyle {
  const _NotifStyle({
    required this.icon,
    required this.fg,
    required this.bg,
  });

  final IconData icon;
  final Color fg;
  final Color bg;
}
