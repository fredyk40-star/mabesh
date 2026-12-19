import 'package:flutter/material.dart';

import '../constants/member_groups.dart';
import '../theme/gmpc_theme.dart';

/// Group Name dropdown shared by member registration and member editing.
/// Choosing "Other" reveals a text field for a custom group name.
class GroupSelector extends StatelessWidget {
  const GroupSelector({
    super.key,
    required this.selected,
    required this.customController,
    required this.onChanged,
  });

  /// One of [kMemberGroups], [kOtherGroup], or empty for not specified.
  final String selected;
  final TextEditingController customController;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final showCustom = selected == kOtherGroup;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: selected,
          isExpanded: true,
          menuMaxHeight: 380,
          decoration: const InputDecoration(
            labelText: 'Group Name (optional)',
            prefixIcon: Icon(Icons.groups_outlined),
          ),
          items: [
            const DropdownMenuItem(value: '', child: Text('Not specified')),
            for (final group in kMemberGroups)
              DropdownMenuItem(value: group, child: Text(group)),
            const DropdownMenuItem(value: kOtherGroup, child: Text('Other')),
          ],
          onChanged: (value) => onChanged(value ?? ''),
        ),
        if (showCustom) ...[
          const SizedBox(height: GmpcSizes.gap),
          TextField(
            controller: customController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Enter group name',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
        ],
      ],
    );
  }
}
