import 'package:flutter/material.dart';

import '../models/member_details.dart';
import '../theme/gmpc_theme.dart';
import '../utils/member_validation.dart';

/// Profile fields shared by member registration and editing, in the agreed
/// priority order: contact/identity first, then optional records.
class MemberDetailsFields extends StatefulWidget {
  const MemberDetailsFields({
    super.key,
    required this.initial,
    required this.onChanged,
    this.showTreasurerNotes = true,
  });

  final MemberDetails initial;
  final ValueChanged<MemberDetails> onChanged;
  final bool showTreasurerNotes;

  @override
  State<MemberDetailsFields> createState() => _MemberDetailsFieldsState();
}

class _MemberDetailsFieldsState extends State<MemberDetailsFields> {
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _emergencyNameController;
  late final TextEditingController _emergencyPhoneController;
  late final TextEditingController _dobController;
  late final TextEditingController _startDateController;
  late final TextEditingController _occupationController;
  late final TextEditingController _nextKinNameController;
  late final TextEditingController _nextKinPhoneController;
  late final TextEditingController _nationalIdController;
  late final TextEditingController _notesController;

  String _gender = '';
  String _maritalStatus = '';
  String _membershipType = 'member';
  DateTime? _dateOfBirth;
  DateTime? _membershipStartDate;
  bool _consentGiven = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _gender = initial.gender ?? '';
    _maritalStatus = initial.maritalStatus ?? '';
    _membershipType = kMembershipTypes.contains(initial.membershipType)
        ? initial.membershipType
        : 'member';
    _dateOfBirth = initial.dateOfBirth;
    _membershipStartDate = initial.membershipStartDate;
    _consentGiven = initial.consentGiven;
    _emailController = TextEditingController(text: initial.email ?? '');
    _addressController = TextEditingController(
      text: initial.residentialAddress ?? '',
    );
    _emergencyNameController = TextEditingController(
      text: initial.emergencyContactName ?? '',
    );
    _emergencyPhoneController = TextEditingController(
      text: initial.emergencyContactPhone ?? '',
    );
    _dobController = TextEditingController(
      text: _dateOfBirth == null ? '' : formatMemberDate(_dateOfBirth!),
    );
    _startDateController = TextEditingController(
      text: _membershipStartDate == null
          ? ''
          : formatMemberDate(_membershipStartDate!),
    );
    _occupationController = TextEditingController(
      text: initial.occupation ?? '',
    );
    _nextKinNameController = TextEditingController(
      text: initial.nextOfKinName ?? '',
    );
    _nextKinPhoneController = TextEditingController(
      text: initial.nextOfKinPhone ?? '',
    );
    _nationalIdController = TextEditingController(
      text: initial.nationalId ?? '',
    );
    _notesController = TextEditingController(
      text: initial.treasurerNotes ?? '',
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _addressController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _dobController.dispose();
    _startDateController.dispose();
    _occupationController.dispose();
    _nextKinNameController.dispose();
    _nextKinPhoneController.dispose();
    _nationalIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _emit() {
    String? clean(TextEditingController controller) {
      final text = controller.text.trim();
      return text.isEmpty ? null : text;
    }

    String? phone(TextEditingController controller) {
      final text = controller.text.trim();
      if (text.isEmpty) return null;
      return isValidGhanaPhone(text) ? normalizeGhanaPhone(text) : text;
    }

    widget.onChanged(
      MemberDetails(
        email: clean(_emailController),
        gender: _gender.isEmpty ? null : _gender,
        dateOfBirth: _dateOfBirth,
        residentialAddress: clean(_addressController),
        emergencyContactName: clean(_emergencyNameController),
        emergencyContactPhone: phone(_emergencyPhoneController),
        membershipStartDate: _membershipStartDate,
        occupation: clean(_occupationController),
        maritalStatus: _maritalStatus.isEmpty ? null : _maritalStatus,
        nextOfKinName: clean(_nextKinNameController),
        nextOfKinPhone: phone(_nextKinPhoneController),
        nationalId: clean(_nationalIdController),
        consentGiven: _consentGiven,
        membershipType: _membershipType,
        treasurerNotes: widget.showTreasurerNotes
            ? clean(_notesController)
            : null,
      ),
    );
  }

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime?> onPicked,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() => onPicked(picked));
    _emit();
  }

  Widget _gap() => const SizedBox(height: GmpcSizes.gap);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email_outlined),
          ),
          onChanged: (_) => _emit(),
        ),
        _gap(),
        DropdownButtonFormField<String>(
          initialValue: _gender,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Gender *',
            prefixIcon: Icon(Icons.wc_outlined),
          ),
          items: [
            const DropdownMenuItem(value: '', child: Text('Select gender')),
            for (final option in kGenderOptions)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (value) {
            setState(() => _gender = value ?? '');
            _emit();
          },
        ),
        _gap(),
        TextField(
          controller: _dobController,
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Date of birth (optional)',
            prefixIcon: Icon(Icons.cake_outlined),
            suffixIcon: Icon(Icons.calendar_today_outlined),
          ),
          onTap: () => _pickDate(
            current: _dateOfBirth,
            onPicked: (value) {
              _dateOfBirth = value;
              _dobController.text = formatMemberDate(value!);
            },
          ),
        ),
        _gap(),
        TextField(
          controller: _addressController,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Residential address / town *',
            prefixIcon: Icon(Icons.home_outlined),
          ),
          onChanged: (_) => _emit(),
        ),
        _gap(),
        TextField(
          controller: _emergencyNameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Emergency contact name',
            prefixIcon: Icon(Icons.contact_emergency_outlined),
          ),
          onChanged: (_) => _emit(),
        ),
        _gap(),
        TextField(
          controller: _emergencyPhoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Emergency contact phone',
            prefixIcon: Icon(Icons.phone_in_talk_outlined),
          ),
          onChanged: (_) => _emit(),
        ),
        _gap(),
        TextField(
          controller: _startDateController,
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Membership start date (optional)',
            prefixIcon: Icon(Icons.event_available_outlined),
            suffixIcon: Icon(Icons.calendar_today_outlined),
          ),
          onTap: () => _pickDate(
            current: _membershipStartDate ?? DateTime.now(),
            onPicked: (value) {
              _membershipStartDate = value;
              _startDateController.text = formatMemberDate(value!);
            },
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Additional details (optional)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: GmpcColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _occupationController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Occupation',
            prefixIcon: Icon(Icons.work_outline),
          ),
          onChanged: (_) => _emit(),
        ),
        _gap(),
        DropdownButtonFormField<String>(
          initialValue: _maritalStatus,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Marital status',
            prefixIcon: Icon(Icons.favorite_border),
          ),
          items: [
            const DropdownMenuItem(value: '', child: Text('Not specified')),
            for (final option in kMaritalStatusOptions)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (value) {
            setState(() => _maritalStatus = value ?? '');
            _emit();
          },
        ),
        _gap(),
        TextField(
          controller: _nextKinNameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Next-of-kin name',
            prefixIcon: Icon(Icons.family_restroom_outlined),
          ),
          onChanged: (_) => _emit(),
        ),
        _gap(),
        TextField(
          controller: _nextKinPhoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Next-of-kin phone',
            prefixIcon: Icon(Icons.phone_forwarded_outlined),
          ),
          onChanged: (_) => _emit(),
        ),
        _gap(),
        TextField(
          controller: _nationalIdController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'National ID (optional)',
            helperText: 'Avoid Ghana Card numbers unless necessary.',
            prefixIcon: Icon(Icons.badge_outlined),
          ),
          onChanged: (_) => _emit(),
        ),
        _gap(),
        DropdownButtonFormField<String>(
          initialValue: _membershipType,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Membership type *',
            prefixIcon: Icon(Icons.card_membership_outlined),
          ),
          items: [
            for (final type in kMembershipTypes)
              DropdownMenuItem(
                value: type,
                child: Text(membershipTypeLabel(type)),
              ),
          ],
          onChanged: (value) {
            setState(() => _membershipType = value ?? 'member');
            _emit();
          },
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: GmpcColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: GmpcColors.border),
          ),
          child: CheckboxListTile(
            value: _consentGiven,
            onChanged: (value) {
              setState(() => _consentGiven = value ?? false);
              _emit();
            },
            title: const Text(
              'Consent to use photo, phone and welfare records',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'For welfare administration and member reminders.',
              style: TextStyle(fontSize: 13, color: GmpcColors.textSecondary),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
        if (widget.showTreasurerNotes) ...[
          _gap(),
          TextField(
            controller: _notesController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Notes (treasurer only)',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.lock_outline),
            ),
            onChanged: (_) => _emit(),
          ),
        ],
      ],
    );
  }
}
