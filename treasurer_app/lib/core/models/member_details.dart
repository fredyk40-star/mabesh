/// Editable profile details collected for a member.
class MemberDetails {
  const MemberDetails({
    this.email,
    this.gender,
    this.dateOfBirth,
    this.residentialAddress,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.membershipStartDate,
    this.occupation,
    this.maritalStatus,
    this.nextOfKinName,
    this.nextOfKinPhone,
    this.nationalId,
    this.consentGiven = false,
    this.membershipType = 'member',
    this.treasurerNotes,
  });

  final String? email;
  final String? gender;
  final DateTime? dateOfBirth;
  final String? residentialAddress;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final DateTime? membershipStartDate;
  final String? occupation;
  final String? maritalStatus;
  final String? nextOfKinName;
  final String? nextOfKinPhone;
  final String? nationalId;
  final bool consentGiven;
  final String membershipType;
  final String? treasurerNotes;

  static const empty = MemberDetails();

  MemberDetails copyWith({
    String? email,
    String? gender,
    DateTime? dateOfBirth,
    bool clearDateOfBirth = false,
    String? residentialAddress,
    String? emergencyContactName,
    String? emergencyContactPhone,
    DateTime? membershipStartDate,
    bool clearMembershipStartDate = false,
    String? occupation,
    String? maritalStatus,
    String? nextOfKinName,
    String? nextOfKinPhone,
    String? nationalId,
    bool? consentGiven,
    String? membershipType,
    String? treasurerNotes,
  }) {
    return MemberDetails(
      email: email ?? this.email,
      gender: gender ?? this.gender,
      dateOfBirth: clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
      residentialAddress: residentialAddress ?? this.residentialAddress,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      membershipStartDate: clearMembershipStartDate
          ? null
          : (membershipStartDate ?? this.membershipStartDate),
      occupation: occupation ?? this.occupation,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      nextOfKinName: nextOfKinName ?? this.nextOfKinName,
      nextOfKinPhone: nextOfKinPhone ?? this.nextOfKinPhone,
      nationalId: nationalId ?? this.nationalId,
      consentGiven: consentGiven ?? this.consentGiven,
      membershipType: membershipType ?? this.membershipType,
      treasurerNotes: treasurerNotes ?? this.treasurerNotes,
    );
  }
}
