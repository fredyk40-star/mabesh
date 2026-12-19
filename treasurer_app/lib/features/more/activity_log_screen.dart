import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../welfare/welfare_actions.dart';

/// Recent local changes (payments, voids, member edits, settings) with time
/// and sync state, built from the local outbox.
class ActivityLogScreen extends StatefulWidget {
  const ActivityLogScreen({super.key, required this.database});

  final AppDatabase database;

  @override
  State<ActivityLogScreen> createState() => _ActivityLogScreenState();
}

class _ActivityLogScreenState extends State<ActivityLogScreen> {
  final _dates = const LiveDateService();
  List<SyncOutboxItem> _items = const [];
  Map<String, Member> _members = const {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.recentOutbox(limit: 60),
      widget.database.allMembers(),
    ]);
    if (!mounted) return;
    final members = results[1] as List<Member>;
    setState(() {
      _items = results[0] as List<SyncOutboxItem>;
      _members = {for (final member in members) member.id: member};
      _loaded = true;
    });
  }

  ({String title, String? detail, IconData icon, Color color}) _describe(
    SyncOutboxItem item,
  ) {
    Map<String, dynamic> payload = const {};
    try {
      payload = jsonDecode(item.payload) as Map<String, dynamic>;
    } catch (_) {}

    switch (item.entityType) {
      case 'member':
        final name = (payload['full_name'] as String?) ?? 'Member';
        if (item.operation == 'insert') {
          return (
            title: 'New member added',
            detail: name,
            icon: Icons.person_add_alt_1_rounded,
            color: GmpcColors.accent,
          );
        }
        if (payload['is_active'] == false) {
          return (
            title: 'Member archived',
            detail: name,
            icon: Icons.archive_outlined,
            color: GmpcColors.textSecondary,
          );
        }
        if (payload['is_active'] == true && payload['status'] == 'active') {
          return (
            title: 'Member updated',
            detail: name,
            icon: Icons.edit_outlined,
            color: GmpcColors.primary,
          );
        }
        return (
          title: 'Member updated',
          detail: name,
          icon: Icons.edit_outlined,
          color: GmpcColors.primary,
        );
      case 'welfare_payment':
        if (item.operation == 'void') {
          final reason = payload['void_reason'] as String?;
          return (
            title: 'Payment voided',
            detail: (reason ?? '').isEmpty ? null : 'Reason: $reason',
            icon: Icons.undo_rounded,
            color: GmpcColors.warning,
          );
        }
        final amount = (payload['amount'] as num?)?.toDouble() ?? 0;
        final month = (payload['month'] as num?)?.toInt() ?? 1;
        final year = payload['year'];
        final member = _members[payload['member_id']];
        final note = payload['note'] as String?;
        return (
          title: 'Payment recorded',
          detail: [
            member?.fullName ?? 'Member',
            if (month >= 1 && month <= 12) '${monthLabels[month - 1]} $year',
            'GH₵ ${amount.toStringAsFixed(2)}',
            if ((note ?? '').isNotEmpty) 'Note: $note',
          ].join('  •  '),
          icon: Icons.check_circle_outline_rounded,
          color: GmpcColors.success,
        );
      case 'welfare_settings':
        return (
          title: 'Welfare settings saved',
          detail: 'Year ${payload['year']}  •  '
              'GH₵ ${(payload['monthly_amount'] as num?)?.toStringAsFixed(0) ?? ''} per month',
          icon: Icons.tune_rounded,
          color: GmpcColors.primary,
        );
      default:
        return (
          title: '${item.entityType} ${item.operation}',
          detail: null,
          icon: Icons.history_rounded,
          color: GmpcColors.textSecondary,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GmpcColors.surface,
      appBar: AppBar(
        title: const Text('Activity Log'),
        centerTitle: true,
        backgroundColor: GmpcColors.primaryDark,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No activity yet. Payments, voids and member edits show here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: GmpcColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(GmpcSizes.pagePadding),
                      itemCount: _items.length,
                      itemBuilder: (context, index) => _tile(_items[index]),
                    ),
                  ),
      ),
    );
  }

  Widget _tile(SyncOutboxItem item) {
    final info = _describe(item);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: info.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(info.icon, color: info.color, size: 21),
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
                        info.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: item.synced
                            ? GmpcColors.successSurface
                            : GmpcColors.warningSurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.synced ? 'Synced' : 'Waiting to sync',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: item.synced
                              ? GmpcColors.success
                              : GmpcColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                if (info.detail != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    info.detail!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: GmpcColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  _dates.formatDateTime(item.createdAt),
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
}
