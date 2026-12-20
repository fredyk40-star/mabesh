import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/sync_status_store.dart';

enum NotificationKind {
  pendingMembers,
  arrears,
  notConfigured,
  pendingSync,
  upToDate,
}

class AppNotification {
  const AppNotification({
    required this.kind,
    required this.title,
    required this.message,
    this.count = 0,
    this.memberId,
  });

  final NotificationKind kind;
  final String title;
  final String message;
  final int count;
  final String? memberId;

  bool get actionable => kind != NotificationKind.upToDate;
}

class NotificationSummary {
  const NotificationSummary({
    required this.items,
    required this.pendingMembers,
    required this.membersInArrears,
    required this.pendingSync,
    required this.configured,
  });

  final List<AppNotification> items;
  final int pendingMembers;
  final int membersInArrears;
  final int pendingSync;
  final bool configured;

  int get badgeCount {
    var count = 0;
    if (pendingMembers > 0) count += 1;
    if (membersInArrears > 0) count += 1;
    if (pendingSync > 0) count += 1;
    if (!configured) count += 1;
    return count;
  }

  static const empty = NotificationSummary(
    items: [],
    pendingMembers: 0,
    membersInArrears: 0,
    pendingSync: 0,
    configured: true,
  );
}

class NotificationService {
  NotificationService({required this.database});

  final AppDatabase database;
  final _dates = const LiveDateService();
  final _syncStatus = const SyncStatusStore();

  Future<NotificationSummary> load(int year) async {
    final results = await Future.wait([
      database.allMembers(),
      database.paymentsForYear(year),
      database.settingForYear(year),
      database.pendingOutboxCount(),
      _syncStatus.lastSync(),
    ]);

    final members = (results[0] as List<Member>)
        .where((m) => m.isActive)
        .toList(growable: false);
    final payments = results[1] as List<WelfarePayment>;
    final setting = results[2] as WelfareSetting?;
    final pendingSync = results[3] as int;
    final lastSync = results[4] as DateTime?;

    final pendingMembers = members
        .where((m) => m.status == 'pending')
        .toList(growable: false);
    final activeMembers = members
        .where((m) => m.status == 'active')
        .toList(growable: false);

    final paidByMember = <String, Set<int>>{};
    for (final p in payments) {
      if (p.status != 'paid') continue;
      (paidByMember[p.memberId] ??= <int>{}).add(p.month);
    }

    final now = _dates.now();
    final dueThrough = year > now.year ? 0 : (year == now.year ? now.month : 12);
    var arrearsMembers = 0;
    if (dueThrough > 0) {
      for (final member in activeMembers) {
        final paid = paidByMember[member.id] ?? const <int>{};
        var owed = false;
        for (var month = 1; month <= dueThrough; month++) {
          if (!paid.contains(month)) {
            owed = true;
            break;
          }
        }
        if (owed) arrearsMembers += 1;
      }
    }

    final items = <AppNotification>[];

    if (pendingMembers.isNotEmpty) {
      items.add(
        AppNotification(
          kind: NotificationKind.pendingMembers,
          title: 'Pending approvals',
          count: pendingMembers.length,
          message:
              '${pendingMembers.length} member${pendingMembers.length == 1 ? '' : 's'} waiting for approval before welfare can be recorded.',
        ),
      );
    }

    if (arrearsMembers > 0) {
      items.add(
        AppNotification(
          kind: NotificationKind.arrears,
          title: 'Members need follow-up',
          count: arrearsMembers,
          message:
              '$arrearsMembers active member${arrearsMembers == 1 ? '' : 's'} owe welfare for $year.',
        ),
      );
    }

    if (setting == null) {
      items.add(
        const AppNotification(
          kind: NotificationKind.notConfigured,
          title: 'Welfare year not set up',
          message:
              'Set the monthly amount and target for this year so totals are accurate.',
        ),
      );
    }

    if (pendingSync > 0) {
      items.add(
        AppNotification(
          kind: NotificationKind.pendingSync,
          title: 'Unsynced changes',
          count: pendingSync,
          message:
              '$pendingSync change${pendingSync == 1 ? '' : 's'} waiting to sync.${lastSync == null ? '' : ' Last sync ${_formatSync(lastSync)}.'}',
        ),
      );
    }

    if (items.isEmpty) {
      items.add(
        const AppNotification(
          kind: NotificationKind.upToDate,
          title: 'All caught up',
          message: 'No pending approvals, arrears follow-up, or sync issues.',
        ),
      );
    }

    return NotificationSummary(
      items: items,
      pendingMembers: pendingMembers.length,
      membersInArrears: arrearsMembers,
      pendingSync: pendingSync,
      configured: setting != null,
    );
  }

  static String _formatSync(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final suffix = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day}/${local.month}/${local.year} $hour:$minute $suffix';
  }
}
