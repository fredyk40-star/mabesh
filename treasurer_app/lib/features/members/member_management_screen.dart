import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/member_groups.dart';
import '../../core/models/member_details.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/member_validation.dart';
import '../../core/widgets/duplicate_member_dialog.dart';
import '../../core/widgets/group_selector.dart';
import '../../core/widgets/member_details_fields.dart';
import '../../data/local/app_database.dart';
import 'member_approval.dart';
import 'member_photo_service.dart';

/// Treasurer screen to manage members: approve web registrations, edit
/// details or codes, and archive members who leave (history is kept).
class MemberManagementScreen extends StatefulWidget {
  const MemberManagementScreen({super.key, required this.database});

  final AppDatabase database;

  @override
  State<MemberManagementScreen> createState() => _MemberManagementScreenState();
}

class _MemberManagementScreenState extends State<MemberManagementScreen> {
  List<Member> _members = const [];
  final Set<String> _selectedIds = {};
  String _filter = 'pending';
  bool _changed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final members = await widget.database.allMembers();
    members.sort(
      (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );
    if (!mounted) return;
    setState(() {
      _members = members;
      final pendingIds = members
          .where((m) => m.isActive && m.status == 'pending')
          .map((m) => m.id)
          .toSet();
      _selectedIds.removeWhere((id) => !pendingIds.contains(id));
    });
  }

  void _toggleSelected(String id) {
    setState(() {
      if (!_selectedIds.add(id)) _selectedIds.remove(id);
    });
  }

  void _setAllSelected(List<Member> members, bool select) {
    setState(() {
      final ids = members.map((m) => m.id);
      if (select) {
        _selectedIds.addAll(ids);
      } else {
        _selectedIds.removeAll(ids);
      }
    });
  }

  Future<void> _approve(List<Member> members) async {
    if (members.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final changed = await confirmAndApproveMembers(
        context,
        widget.database,
        members,
      );
      if (changed && mounted) {
        _changed = true;
        setState(() => _selectedIds.removeAll(members.map((m) => m.id)));
        await _load();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject(List<Member> members) async {
    if (members.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final changed = await confirmAndRejectMembers(
        context,
        widget.database,
        members,
      );
      if (changed && mounted) {
        _changed = true;
        setState(() => _selectedIds.removeAll(members.map((m) => m.id)));
        await _load();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<Member> get _shown {
    switch (_filter) {
      case 'pending':
        return _members
            .where((m) => m.isActive && m.status == 'pending')
            .toList();
      case 'active':
        return _members
            .where((m) => m.isActive && m.status == 'active')
            .toList();
      case 'archived':
        return _members.where((m) => !m.isActive).toList();
      default:
        return _members.where((m) => m.isActive).toList();
    }
  }

  Future<void> _openEditor(Member member) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            MemberEditScreen(database: widget.database, member: member),
      ),
    );
    if (saved == true) _changed = true;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _members
        .where((m) => m.isActive && m.status == 'pending')
        .length;
    final shown = _shown;
    final selectedPending = _filter == 'pending'
        ? shown.where((m) => _selectedIds.contains(m.id)).toList()
        : const <Member>[];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: GmpcColors.surface,
        appBar: AppBar(title: const Text('Manage Members'), centerTitle: true),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(
                      'pending',
                      'Pending${pendingCount > 0 ? ' ($pendingCount)' : ''}',
                    ),
                    _chip('active', 'Active'),
                    _chip('archived', 'Archived'),
                    _chip('all', 'All'),
                  ],
                ),
              ),
              if (_filter == 'pending' && shown.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: PendingBulkBar(
                    total: shown.length,
                    selectedCount: selectedPending.length,
                    allSelected: selectedPending.length == shown.length,
                    busy: _busy,
                    onSelectAll: (value) => _setAllSelected(shown, value),
                    onClear: () => setState(
                      () => _selectedIds.removeAll(shown.map((m) => m.id)),
                    ),
                    onApprove: () => _approve(selectedPending),
                    onReject: () => _reject(selectedPending),
                  ),
                ),
              Expanded(
                child: shown.isEmpty
                    ? Center(
                        child: Text(
                          _filter == 'pending'
                              ? 'No pending registrations.'
                              : 'No members here.',
                          style: const TextStyle(
                            fontSize: 17,
                            color: GmpcColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(GmpcSizes.pagePadding),
                        itemCount: shown.length,
                        itemBuilder: (context, index) {
                          final member = shown[index];
                          return _tile(member);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String value, String label) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: selected ? GmpcColors.primaryDark : GmpcColors.textPrimary,
      ),
      side: BorderSide(
        color: selected ? GmpcColors.primary : GmpcColors.border,
      ),
      selectedColor: GmpcColors.primary.withValues(alpha: 0.12),
      backgroundColor: GmpcColors.background,
      showCheckmark: false,
      onSelected: (_) => setState(() {
        _filter = value;
        _selectedIds.clear();
      }),
    );
  }

  Widget _tile(Member member) {
    final archived = !member.isActive;
    final pending = member.isActive && member.status == 'pending';
    final selectable = _filter == 'pending' && pending;
    final selected = _selectedIds.contains(member.id);
    final badge = archived
        ? 'Archived'
        : pending
        ? 'Pending approval'
        : 'Active';
    final badgeColor = archived
        ? GmpcColors.textSecondary
        : pending
        ? const Color(0xFFB45309)
        : GmpcColors.success;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: GmpcColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GmpcSizes.radius),
          side: BorderSide(
            color: selected ? GmpcColors.primary : GmpcColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openEditor(member),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selectable)
                  Padding(
                    padding: const EdgeInsets.only(right: 4, top: 2),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Checkbox(
                        value: selected,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (_) => _toggleSelected(member.id),
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member.fullName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${member.memberCode ?? 'No code yet'}  •  $badge',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: badgeColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (member.phone != null &&
                                    member.phone!.isNotEmpty)
                                  Text(
                                    member.phone!,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: GmpcColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.edit_outlined,
                              color: GmpcColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      if (pending) ...[
                        const SizedBox(height: 10),
                        PendingDecisionButtons(
                          busy: _busy,
                          onApprove: () => _approve([member]),
                          onReject: () => _reject([member]),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Edit one member: name, phone, group, code and photo. Also approves a
/// pending registration or archives/restores the member.
class MemberEditScreen extends StatefulWidget {
  const MemberEditScreen({
    super.key,
    required this.database,
    required this.member,
  });

  final AppDatabase database;
  final Member member;

  @override
  State<MemberEditScreen> createState() => _MemberEditScreenState();
}

class _MemberEditScreenState extends State<MemberEditScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _customGroupController;
  late final TextEditingController _codeController;
  final _photoService = MemberPhotoService();

  late Member _member;
  late MemberDetails _details;
  String _selectedGroup = '';
  String? _photoPath;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _member = widget.member;
    _details = MemberDetails(
      email: _member.email,
      gender: _member.gender,
      dateOfBirth: _member.dateOfBirth,
      residentialAddress: _member.residentialAddress,
      emergencyContactName: _member.emergencyContactName,
      emergencyContactPhone: _member.emergencyContactPhone,
      membershipStartDate: _member.membershipStartDate,
      occupation: _member.occupation,
      maritalStatus: _member.maritalStatus,
      nextOfKinName: _member.nextOfKinName,
      nextOfKinPhone: _member.nextOfKinPhone,
      nationalId: _member.nationalId,
      consentGiven: _member.consentGiven,
      membershipType: _member.membershipType,
      treasurerNotes: _member.treasurerNotes,
    );
    _nameController = TextEditingController(text: _member.fullName);
    _phoneController = TextEditingController(text: _member.phone ?? '');
    _customGroupController = TextEditingController();
    final existingGroup = (_member.groupName ?? '').trim();
    if (existingGroup.isEmpty) {
      _selectedGroup = '';
    } else if (kMemberGroups.contains(existingGroup)) {
      _selectedGroup = existingGroup;
    } else {
      _selectedGroup = kOtherGroup;
      _customGroupController.text = existingGroup;
    }
    _codeController = TextEditingController(text: _member.memberCode ?? '');
    _photoPath = _member.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _customGroupController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _busy = true);
    try {
      final path = await _photoService.pickAndStore(
        memberId: _member.id,
        source: source,
      );
      if (path != null && mounted) setState(() => _photoPath = path);
    } catch (_) {
      _showMessage('Could not process the photo. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _clean(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _save({
    String? status,
    bool? archived,
    bool close = true,
  }) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Enter the member’s full name.');
      return;
    }
    final phoneError = validateGhanaPhone(_phoneController.text, required: true);
    if (phoneError != null) {
      _showMessage(phoneError);
      return;
    }
    final rawPhone = _phoneController.text.trim();
    final phone = rawPhone.isEmpty ? null : normalizeGhanaPhone(rawPhone);
    final typedCode = _clean(_codeController.text);
    if (typedCode != null && !RegExp(r'^GMPC-\d{4,}$').hasMatch(typedCode)) {
      _showMessage('Code format must look like GMPC-12345678.');
      return;
    }
    String? groupName;
    if (_selectedGroup == kOtherGroup) {
      final custom = _customGroupController.text.trim();
      if (custom.isEmpty) {
        _showMessage('Enter the group name or choose a group.');
        return;
      }
      groupName = custom;
    } else if (_selectedGroup.isNotEmpty) {
      groupName = _selectedGroup;
    } else {
      _showMessage('Select a group name.');
      return;
    }
    final detailsError = validateMemberDetails(
      _details,
      requireGender: true,
      requireResidentialAddress: true,
      requireMembershipType: true,
    );
    if (detailsError != null) {
      _showMessage(detailsError);
      return;
    }

    setState(() => _busy = true);
    try {
      if (status == null && archived == null) {
        final duplicates = await widget.database.findDuplicateMembers(
          fullName: name,
          phone: phone,
          excludeId: _member.id,
        );
        if (duplicates.isNotEmpty) {
          if (!mounted) return;
          final proceed = await confirmDuplicateMember(context, duplicates);
          if (!proceed) return;
        }
      }
      await widget.database.updateMember(
        id: _member.id,
        fullName: name,
        phone: phone,
        groupName: groupName,
        email: _details.email,
        gender: _details.gender,
        dateOfBirth: _details.dateOfBirth,
        residentialAddress: _details.residentialAddress,
        emergencyContactName: _details.emergencyContactName,
        emergencyContactPhone: _details.emergencyContactPhone,
        membershipStartDate: _details.membershipStartDate,
        occupation: _details.occupation,
        maritalStatus: _details.maritalStatus,
        nextOfKinName: _details.nextOfKinName,
        nextOfKinPhone: _details.nextOfKinPhone,
        nationalId: _details.nationalId,
        consentGiven: _details.consentGiven,
        membershipType: _details.membershipType,
        treasurerNotes: _details.treasurerNotes,
        replaceDetails: true,
        memberCode: typedCode,
        photoPath: _photoPath,
        status: status,
        isActive: archived == null ? null : !archived,
      );
      if (!mounted) return;
      final message = status == 'active'
          ? 'Member approved — now active.'
          : archived == true
          ? 'Member archived.'
          : archived == false
          ? 'Member restored.'
          : 'Member saved.';
      _showMessage(close ? message : 'Saved.');
      if (close) {
        Navigator.of(context).pop(true);
      } else {
        final members = await widget.database.allMembers();
        final fresh = members.where((m) => m.id == _member.id);
        if (mounted && fresh.isNotEmpty) {
          setState(() => _member = fresh.first);
          _codeController.text = _member.memberCode ?? '';
        }
      }
    } catch (_) {
      _showMessage('Could not save the member. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _archive() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive member?'),
        content: Text(
          '${_member.fullName} will be hidden from the payment list. '
          'Payment history is kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _save(archived: true, close: false);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final archived = !_member.isActive;
    final pending = _member.status == 'pending';
    final photo = _photoPath;

    return Scaffold(
      backgroundColor: GmpcColors.background,
      appBar: AppBar(title: const Text('Edit Member'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(GmpcSizes.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: GmpcColors.surface,
                    borderRadius: BorderRadius.circular(GmpcSizes.radius),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: photo == null || !File(photo).existsSync()
                      ? const Icon(
                          Icons.person_outline,
                          size: 56,
                          color: GmpcColors.textSecondary,
                        )
                      : Image.file(File(photo), fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _pickPhoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _pickPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
              if (pending) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Text(
                    'This member registered from the web and is waiting for '
                    'approval. Check the code, then tap Approve.',
                    style: TextStyle(fontSize: 15, color: Color(0xFF92400E)),
                  ),
                ),
              ],
              if (archived) ...[
                const SizedBox(height: 16),
                const Text(
                  'This member is archived and hidden from the payment list.',
                  style: TextStyle(
                    fontSize: 15,
                    color: GmpcColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Fields marked * are required.',
                style: TextStyle(fontSize: 13, color: GmpcColors.textSecondary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: GmpcSizes.gap),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number *',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: GmpcSizes.gap),
              GroupSelector(
                selected: _selectedGroup,
                customController: _customGroupController,
                onChanged: (value) => setState(() => _selectedGroup = value),
              ),
              const SizedBox(height: GmpcSizes.gap),
              MemberDetailsFields(
                initial: _details,
                onChanged: (value) => _details = value,
                showTreasurerNotes: true,
              ),
              const SizedBox(height: GmpcSizes.gap),
              TextField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'GMPC Code',
                  hintText: 'GMPC-12345678',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: ElevatedButton.icon(
                  onPressed: _busy ? null : () => _save(),
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_busy ? 'Saving…' : 'Save Changes'),
                ),
              ),
              if (pending) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: GmpcSizes.minTapHeight,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => _save(status: 'active'),
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('Approve Member'),
                  ),
                ),
              ],
              if (!archived && !pending) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: GmpcSizes.minTapHeight,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _archive,
                    icon: const Icon(Icons.archive_outlined),
                    label: const Text('Archive Member'),
                  ),
                ),
              ],
              if (archived) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: GmpcSizes.minTapHeight,
                  child: OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _save(archived: false, close: false),
                    icon: const Icon(Icons.unarchive_outlined),
                    label: const Text('Restore Member'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
