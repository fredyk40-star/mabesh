import 'package:flutter/material.dart';

import '../../core/theme/gmpc_theme.dart';
import '../../core/widgets/member_avatar.dart';
import '../../data/local/app_database.dart';

/// Searchable member picker used by the dashboard's "Record payment" action
/// so the treasurer can jump straight to a member's month grid.
class MemberPickerSheet extends StatefulWidget {
  const MemberPickerSheet({
    super.key,
    required this.database,
    required this.year,
  });

  final AppDatabase database;
  final int year;

  static Future<Member?> show(
    BuildContext context, {
    required AppDatabase database,
    required int year,
  }) {
    return showModalBottomSheet<Member>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GmpcColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(GmpcSizes.radiusHeader),
        ),
      ),
      builder: (_) => MemberPickerSheet(database: database, year: year),
    );
  }

  @override
  State<MemberPickerSheet> createState() => _MemberPickerSheetState();
}

class _MemberPickerSheetState extends State<MemberPickerSheet> {
  final _searchController = TextEditingController();
  List<Member> _members = const [];
  List<WelfarePayment> _payments = const [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.database.allMembers(),
      widget.database.paymentsForYear(widget.year),
    ]);
    if (!mounted) return;
    setState(() {
      _members =
          (results[0] as List<Member>)
              .where((member) => member.isActive && member.status == 'active')
              .toList()
            ..sort(
              (a, b) =>
                  a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
            );
      _payments = results[1] as List<WelfarePayment>;
    });
  }

  List<Member> get _shown {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _members;
    return _members
        .where(
          (member) =>
              member.fullName.toLowerCase().contains(query) ||
              (member.phone ?? '').toLowerCase().contains(query) ||
              (member.memberCode ?? '').toLowerCase().contains(query) ||
              (member.groupName ?? '').toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.82;
    final keyboard = media.viewInsets.bottom;

    return SafeArea(
      child: SizedBox(
        height: maxHeight,
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Record payment',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: GmpcColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose an approved member for ${widget.year}',
                    style: GmpcText.caption,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search name, phone or GMPC code',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(
                      child: Text(
                        _members.isEmpty
                            ? 'No approved members yet.'
                            : 'No member matches your search.',
                        style: const TextStyle(
                          fontSize: 15,
                          color: GmpcColors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: shown.length,
                      itemBuilder: (context, index) => _tile(shown[index]),
                    ),
            ),
          ],
          ),
        ),
      ),
    );
  }

  Widget _tile(Member member) {
    final paid = _payments
        .where((p) => p.memberId == member.id && p.status == 'paid')
        .length;
    final label = member.memberCode ?? 'Pending ID';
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
          onTap: () => Navigator.pop(context, member),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                        '$label  •  $paid/12 paid',
                        style: GmpcText.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
