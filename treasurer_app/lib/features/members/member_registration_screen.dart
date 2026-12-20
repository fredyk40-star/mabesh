import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/member_groups.dart';
import '../../core/models/member_details.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/member_validation.dart';
import '../../core/widgets/duplicate_member_dialog.dart';
import '../../core/widgets/group_selector.dart';
import '../../core/widgets/member_details_fields.dart';
import '../../data/local/app_database.dart';
import 'member_photo_service.dart';

/// Registers a member offline first. The GMPC code arrives from Supabase on
/// sync; until then the dashboard shows a "Pending ID" badge.
class MemberRegistrationScreen extends StatefulWidget {
  const MemberRegistrationScreen({super.key, required this.database});

  final AppDatabase database;

  @override
  State<MemberRegistrationScreen> createState() =>
      _MemberRegistrationScreenState();
}

class _MemberRegistrationScreenState extends State<MemberRegistrationScreen> {
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _customGroupController = TextEditingController();
  final _photoService = MemberPhotoService();
  final _uuid = const Uuid();

  String _selectedGroup = '';
  String? _photoPath;
  MemberDetails _details = MemberDetails.empty;
  bool _busy = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _customGroupController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final id = _uuid.v4();
    setState(() => _busy = true);
    try {
      final path = await _photoService.pickAndStore(
        memberId: id,
        source: source,
      );
      if (path != null && mounted) setState(() => _photoPath = path);
    } catch (_) {
      _showMessage('Could not process the photo. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final name = _fullNameController.text.trim();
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
      final duplicates = await widget.database.findDuplicateMembers(
        fullName: name,
        phone: phone,
      );
      if (duplicates.isNotEmpty) {
        if (!mounted) return;
        final proceed = await confirmDuplicateMember(context, duplicates);
        if (!proceed) return;
      }

      final id = _uuid.v4();
      String? storedPhoto = _photoPath;
      if (storedPhoto != null) {
        final target = '$id.jpg';
        final file = File(storedPhoto);
        if (await file.exists()) {
          final newPath = file.parent.path;
          storedPhoto = '$newPath${Platform.pathSeparator}$target';
          await file.rename(storedPhoto);
        }
      }

      await widget.database.saveMember(
        id: id,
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
        photoPath: storedPhoto,
        createdAt: DateTime.now(),
      );

      if (!mounted) return;
      await _showSavedConfirmation();
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      _showMessage('Could not save the member. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showSavedConfirmation() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Member registered'),
        content: const Text(
          'Saved as Pending approval.\n\n'
          'The GMPC ID is assigned when you sync from the dashboard.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GmpcColors.background,
      appBar: AppBar(title: const Text('Register Member'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(GmpcSizes.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: GmpcColors.surface,
                    borderRadius: BorderRadius.circular(GmpcSizes.radius),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _photoPath == null
                      ? const Icon(
                          Icons.person_outline,
                          size: 64,
                          color: GmpcColors.textSecondary,
                        )
                      : Image.file(File(_photoPath!), fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: GmpcSizes.gap),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Take Photo'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose from Gallery'),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Fields marked * are required.',
                style: TextStyle(fontSize: 13, color: GmpcColors.textSecondary),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _fullNameController,
                textCapitalization: TextCapitalization.words,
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
                  hintText: '024 123 4567',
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
                initial: MemberDetails.empty,
                onChanged: (value) => _details = value,
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: ElevatedButton.icon(
                  onPressed: _busy ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_busy ? 'Saving…' : 'Save Member'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
