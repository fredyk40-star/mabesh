import 'package:flutter/material.dart';

import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';

/// Confirms and approves one or more pending registrations.
///
/// Returns true when at least one member was approved so the caller can
/// reload and refresh other tabs.
Future<bool> confirmAndApproveMembers(
  BuildContext context,
  AppDatabase database,
  List<Member> members,
) async {
  if (members.isEmpty) return false;
  final single = members.length == 1;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        single ? 'Approve member?' : 'Approve ${members.length} members?',
      ),
      content: Text(
        single
            ? '${members.first.fullName} will become an active member and '
                  'can start paying welfare.'
            : '${members.length} pending registrations will become active '
                  'members and can start paying welfare.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(single ? 'Approve' : 'Approve all'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  var approved = 0;
  try {
    for (final member in members) {
      await database.approveMember(member.id);
      approved++;
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              approved == 0
                  ? 'Could not approve. Try again.'
                  : 'Approved $approved of ${members.length}. Try the rest again.',
            ),
          ),
        );
    }
    return approved > 0;
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            approved == 1
                ? 'Member approved — now active.'
                : '$approved members approved — now active.',
          ),
        ),
      );
  }
  return approved > 0;
}

/// Confirms and rejects pending registrations by moving them to Archived.
///
/// Rejected records are kept (never hard-deleted) and can be restored later.
Future<bool> confirmAndRejectMembers(
  BuildContext context,
  AppDatabase database,
  List<Member> members,
) async {
  if (members.isEmpty) return false;
  final single = members.length == 1;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        single
            ? 'Reject registration?'
            : 'Reject ${members.length} registrations?',
      ),
      content: Text(
        single
            ? '${members.first.fullName} will be moved to Archived and removed '
                  'from the pending list. You can restore this record later.'
            : 'These ${members.length} registrations will be moved to Archived '
                  'and removed from the pending list. You can restore them later.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: GmpcColors.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(single ? 'Reject' : 'Reject all'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  var rejected = 0;
  try {
    for (final member in members) {
      await database.setMemberArchived(member.id, archived: true);
      rejected++;
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              rejected == 0
                  ? 'Could not reject. Try again.'
                  : 'Rejected $rejected of ${members.length}. Try the rest again.',
            ),
          ),
        );
    }
    return rejected > 0;
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            rejected == 1
                ? 'Registration rejected — moved to Archived.'
                : '$rejected registrations rejected — moved to Archived.',
          ),
        ),
      );
  }
  return rejected > 0;
}

/// Compact Approve / Reject pair shown directly on a pending member card.
class PendingDecisionButtons extends StatelessWidget {
  const PendingDecisionButtons({
    super.key,
    required this.onApprove,
    required this.onReject,
    this.busy = false,
    this.height = 42,
  });

  final VoidCallback onApprove;
  final VoidCallback onReject;
  final bool busy;
  final double height;

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(fontSize: 13, fontWeight: FontWeight.w700);
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          SizedBox(
            height: 38,
            child: FilledButton.icon(
              onPressed: busy ? null : onApprove,
              style: FilledButton.styleFrom(
                backgroundColor: GmpcColors.success,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                textStyle: textStyle,
              ),
              icon: const Icon(Icons.check_rounded, size: 16),
              label: const Text('Approve'),
            ),
          ),
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: busy ? null : onReject,
              style: OutlinedButton.styleFrom(
                foregroundColor: GmpcColors.error,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                side: const BorderSide(color: GmpcColors.error),
                textStyle: textStyle,
              ),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: const Text('Reject'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Selection toolbar for the Pending filter: select all + bulk approve/reject.
class PendingBulkBar extends StatelessWidget {
  const PendingBulkBar({
    super.key,
    required this.total,
    required this.selectedCount,
    required this.allSelected,
    required this.busy,
    required this.onSelectAll,
    required this.onClear,
    required this.onApprove,
    required this.onReject,
  });

  final int total;
  final int selectedCount;
  final bool allSelected;
  final bool busy;
  final ValueChanged<bool> onSelectAll;
  final VoidCallback onClear;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final noneSelected = selectedCount == 0 || busy;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GmpcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: Checkbox(
                  value: allSelected,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: busy
                      ? null
                      : (value) => onSelectAll(value ?? false),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  selectedCount == 0
                      ? 'Select all ($total)'
                      : '$selectedCount of $total selected',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: GmpcColors.textPrimary,
                  ),
                ),
              ),
              if (selectedCount > 0)
                TextButton(
                  onPressed: busy ? null : onClear,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                height: 40,
                child: FilledButton.icon(
                  onPressed: noneSelected ? null : onApprove,
                  style: FilledButton.styleFrom(
                    backgroundColor: GmpcColors.success,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.done_all_rounded, size: 16),
                  label: const Text('Approve selected'),
                ),
              ),
              SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: noneSelected ? null : onReject,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: GmpcColors.error,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    side: const BorderSide(color: GmpcColors.error),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.block_rounded, size: 16),
                  label: const Text('Reject selected'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
