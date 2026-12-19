import 'package:flutter/material.dart';

import '../../data/local/app_database.dart';

/// Quotes a member's GMPC code or phone as a short duplicate label.
String duplicateMemberLabel(Member member) {
  final code = (member.memberCode ?? '').trim();
  final phone = (member.phone ?? '').trim();
  final parts = [
    member.fullName,
    if (code.isNotEmpty) code,
    if (phone.isNotEmpty) phone,
  ];
  return parts.join(' • ');
}

/// Advisory duplicate warning shared by registration and editing. Returns
/// true when the treasurer confirms the record should be saved anyway.
Future<bool> confirmDuplicateMember(
  BuildContext context,
  List<Member> duplicates,
) async {
  final names = duplicates.map(duplicateMemberLabel).join('\n');
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Possible duplicate'),
      content: Text(
        'Another member already has the same phone number or name:\n\n'
        '$names\n\n'
        'Save anyway?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Save anyway'),
        ),
      ],
    ),
  );
  return result == true;
}
