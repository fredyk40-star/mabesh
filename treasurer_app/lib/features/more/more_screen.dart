import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/year_switcher.dart';
import '../../data/local/app_database.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/sync_service.dart';
import '../../data/services/sync_status_store.dart';
import '../auth/login_screen.dart';
import '../members/member_management_screen.dart';
import 'activity_log_screen.dart';
import '../settings/account_security_screen.dart';
import '../settings/welfare_setup_screen.dart';
import '../notifications/notification_bell.dart';

/// More tab: settings, security, sync and account actions on one clean page.
class MoreScreen extends StatefulWidget {
  const MoreScreen({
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
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final _syncStatus = const SyncStatusStore();
  WelfareSetting? _setting;
  bool _busy = false;
  bool _syncing = false;
  int _memberCount = 0;
  int _pendingCount = 0;
  int _pendingSync = 0;
  DateTime? _lastSync;

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_onRefresh);
    _load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() => _load();

  @override
  void didUpdateWidget(MoreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year) _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.settingForYear(widget.year),
      widget.database.allMembers(),
      widget.database.pendingOutboxCount(),
      _syncStatus.lastSync(),
    ]);
    if (!mounted) return;
    final members = results[1] as List<Member>;
    setState(() {
      _setting = results[0] as WelfareSetting?;
      _memberCount = members
          .where((m) => m.isActive && m.status == 'active')
          .length;
      _pendingCount = members
          .where((m) => m.isActive && m.status == 'pending')
          .length;
      _pendingSync = results[2] as int;
      _lastSync = results[3] as DateTime?;
    });
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WelfareSetupScreen(
          year: widget.year,
          database: widget.database,
          existing: _setting,
        ),
      ),
    );
    widget.refresh.notifyChanged();
  }

  Future<void> _openSecurity() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AccountSecurityScreen()));
  }

  Future<void> _openActivityLog() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActivityLogScreen(database: widget.database),
      ),
    );
    widget.refresh.notifyChanged();
  }

  Future<void> _openManageMembers() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemberManagementScreen(database: widget.database),
      ),
    );
    widget.refresh.notifyChanged();
  }

  Future<void> _sync() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      final result = await SyncService(database: widget.database).syncNow();
      if (result.errors.isEmpty && result.failed == 0) {
        await _syncStatus.markSynced();
      }
      final text = result.errors.isEmpty
          ? result.summary
          : '${result.summary} Issues: ${result.errors.join('; ')}';
      _message(text);
      widget.refresh.notifyChanged();
    } catch (e) {
      _message('Sync failed: $e');
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'This clears the saved session and fingerprint access on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      if (AppConstants.hasSupabaseConfig) {
        await AuthService().clearSessionForHandover();
      }
    } catch (_) {
      // Sign out locally even when the server cannot be reached.
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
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
            _header(),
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
                  _summaryCard(),
                  const SizedBox(height: 20),
                  _sectionTitle('Welfare'),
                  const SizedBox(height: 10),
                  _group([
                    _tile(
                      icon: Icons.tune_rounded,
                      title: 'Welfare Settings',
                      subtitle: _setting == null
                          ? 'Set monthly amount for ${widget.year}'
                          : '${formatMoney(_setting!.monthlyAmount, decimals: 0)} '
                                'per month for ${widget.year}',
                      onTap: _openSettings,
                    ),
                    _divider(),
                    _tile(
                      icon: Icons.verified_user_outlined,
                      title: 'Manage Members',
                      subtitle: _pendingCount > 0
                          ? '$_pendingCount pending approval'
                          : 'Approve, edit or archive members',
                      badge: _pendingCount > 0 ? '$_pendingCount' : null,
                      onTap: _openManageMembers,
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _sectionTitle('Sync & account'),
                  const SizedBox(height: 10),
                  _group([
                    _tile(
                      icon: Icons.sync_rounded,
                      title: 'Sync now',
                      subtitle: _pendingSync > 0
                          ? '$_pendingSync change${_pendingSync == 1 ? '' : 's'} waiting to sync'
                          : _lastSync == null
                          ? 'All changes synced'
                          : 'All synced  •  '
                                '${const LiveDateService().formatDateTime(_lastSync!)}',
                      trailing: _syncing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            )
                          : null,
                      onTap: _syncing ? null : _sync,
                    ),
                    _divider(),
                    _tile(
                      icon: Icons.history_rounded,
                      title: 'Activity Log',
                      subtitle: 'Recent payments, voids and member edits',
                      onTap: _openActivityLog,
                    ),
                    _divider(),
                    _tile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Account Security',
                      subtitle: 'Change email, password and device access',
                      onTap: _openSecurity,
                    ),
                    _divider(),
                    _tile(
                      icon: Icons.logout_rounded,
                      title: 'Sign out',
                      subtitle: 'Clear session and fingerprint on this device',
                      color: GmpcColors.error,
                      onTap: _busy ? null : _signOut,
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _aboutCard(),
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
      title: 'More',
      subtitle: 'Settings, sync and account tools',
      actions: [
        NotificationBell(
          database: widget.database,
          year: widget.year,
          refresh: widget.refresh,
        ),
        YearSwitcher(year: widget.year, onChanged: widget.onYearChange),
      ],
    );
  }

  Widget _summaryCard() {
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
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: GmpcColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Image.asset(AppConstants.logoAsset),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.orgName,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '$_memberCount active members  •  '
                  '$_pendingCount pending  •  welfare ${widget.year}',
                  style: const TextStyle(
                    fontSize: 13,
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

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: GmpcColors.textSecondary,
      ),
    );
  }

  Widget _group(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GmpcColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _divider() {
    return const Divider(height: 1, indent: 58);
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    String? badge,
    Widget? trailing,
    Color? color,
  }) {
    final tint = color ?? GmpcColors.primary;
    return Material(
      color: GmpcColors.background,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: tint, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: color ?? GmpcColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: GmpcColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: GmpcColors.warningSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: GmpcColors.warning,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    color: onTap == null
                        ? GmpcColors.textSecondary.withValues(alpha: 0.4)
                        : GmpcColors.textSecondary,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aboutCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GmpcColors.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppConstants.systemName,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 4),
          Text(
            'Treasurer app  •  Offline-first  •  Works without internet, '
            'then syncs when online.',
            style: TextStyle(fontSize: 13, color: GmpcColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
