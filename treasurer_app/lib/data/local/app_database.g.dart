// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MembersTable extends Members with TableInfo<$MembersTable, Member> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberCodeMeta = const VerificationMeta(
    'memberCode',
  );
  @override
  late final GeneratedColumn<String> memberCode = GeneratedColumn<String>(
    'member_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupNameMeta = const VerificationMeta(
    'groupName',
  );
  @override
  late final GeneratedColumn<String> groupName = GeneratedColumn<String>(
    'group_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<DateTime> dateOfBirth = GeneratedColumn<DateTime>(
    'date_of_birth',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _residentialAddressMeta =
      const VerificationMeta('residentialAddress');
  @override
  late final GeneratedColumn<String> residentialAddress =
      GeneratedColumn<String>(
        'residential_address',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _emergencyContactNameMeta =
      const VerificationMeta('emergencyContactName');
  @override
  late final GeneratedColumn<String> emergencyContactName =
      GeneratedColumn<String>(
        'emergency_contact_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _emergencyContactPhoneMeta =
      const VerificationMeta('emergencyContactPhone');
  @override
  late final GeneratedColumn<String> emergencyContactPhone =
      GeneratedColumn<String>(
        'emergency_contact_phone',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _membershipStartDateMeta =
      const VerificationMeta('membershipStartDate');
  @override
  late final GeneratedColumn<DateTime> membershipStartDate =
      GeneratedColumn<DateTime>(
        'membership_start_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _occupationMeta = const VerificationMeta(
    'occupation',
  );
  @override
  late final GeneratedColumn<String> occupation = GeneratedColumn<String>(
    'occupation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maritalStatusMeta = const VerificationMeta(
    'maritalStatus',
  );
  @override
  late final GeneratedColumn<String> maritalStatus = GeneratedColumn<String>(
    'marital_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextOfKinNameMeta = const VerificationMeta(
    'nextOfKinName',
  );
  @override
  late final GeneratedColumn<String> nextOfKinName = GeneratedColumn<String>(
    'next_of_kin_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextOfKinPhoneMeta = const VerificationMeta(
    'nextOfKinPhone',
  );
  @override
  late final GeneratedColumn<String> nextOfKinPhone = GeneratedColumn<String>(
    'next_of_kin_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nationalIdMeta = const VerificationMeta(
    'nationalId',
  );
  @override
  late final GeneratedColumn<String> nationalId = GeneratedColumn<String>(
    'national_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consentGivenMeta = const VerificationMeta(
    'consentGiven',
  );
  @override
  late final GeneratedColumn<bool> consentGiven = GeneratedColumn<bool>(
    'consent_given',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("consent_given" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _consentAtMeta = const VerificationMeta(
    'consentAt',
  );
  @override
  late final GeneratedColumn<DateTime> consentAt = GeneratedColumn<DateTime>(
    'consent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _membershipTypeMeta = const VerificationMeta(
    'membershipType',
  );
  @override
  late final GeneratedColumn<String> membershipType = GeneratedColumn<String>(
    'membership_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('member'),
  );
  static const VerificationMeta _treasurerNotesMeta = const VerificationMeta(
    'treasurerNotes',
  );
  @override
  late final GeneratedColumn<String> treasurerNotes = GeneratedColumn<String>(
    'treasurer_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    memberCode,
    fullName,
    phone,
    groupName,
    email,
    photoPath,
    photoUrl,
    status,
    isActive,
    gender,
    dateOfBirth,
    residentialAddress,
    emergencyContactName,
    emergencyContactPhone,
    membershipStartDate,
    occupation,
    maritalStatus,
    nextOfKinName,
    nextOfKinPhone,
    nationalId,
    consentGiven,
    consentAt,
    membershipType,
    treasurerNotes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<Member> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('member_code')) {
      context.handle(
        _memberCodeMeta,
        memberCode.isAcceptableOrUnknown(data['member_code']!, _memberCodeMeta),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('group_name')) {
      context.handle(
        _groupNameMeta,
        groupName.isAcceptableOrUnknown(data['group_name']!, _groupNameMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    }
    if (data.containsKey('residential_address')) {
      context.handle(
        _residentialAddressMeta,
        residentialAddress.isAcceptableOrUnknown(
          data['residential_address']!,
          _residentialAddressMeta,
        ),
      );
    }
    if (data.containsKey('emergency_contact_name')) {
      context.handle(
        _emergencyContactNameMeta,
        emergencyContactName.isAcceptableOrUnknown(
          data['emergency_contact_name']!,
          _emergencyContactNameMeta,
        ),
      );
    }
    if (data.containsKey('emergency_contact_phone')) {
      context.handle(
        _emergencyContactPhoneMeta,
        emergencyContactPhone.isAcceptableOrUnknown(
          data['emergency_contact_phone']!,
          _emergencyContactPhoneMeta,
        ),
      );
    }
    if (data.containsKey('membership_start_date')) {
      context.handle(
        _membershipStartDateMeta,
        membershipStartDate.isAcceptableOrUnknown(
          data['membership_start_date']!,
          _membershipStartDateMeta,
        ),
      );
    }
    if (data.containsKey('occupation')) {
      context.handle(
        _occupationMeta,
        occupation.isAcceptableOrUnknown(data['occupation']!, _occupationMeta),
      );
    }
    if (data.containsKey('marital_status')) {
      context.handle(
        _maritalStatusMeta,
        maritalStatus.isAcceptableOrUnknown(
          data['marital_status']!,
          _maritalStatusMeta,
        ),
      );
    }
    if (data.containsKey('next_of_kin_name')) {
      context.handle(
        _nextOfKinNameMeta,
        nextOfKinName.isAcceptableOrUnknown(
          data['next_of_kin_name']!,
          _nextOfKinNameMeta,
        ),
      );
    }
    if (data.containsKey('next_of_kin_phone')) {
      context.handle(
        _nextOfKinPhoneMeta,
        nextOfKinPhone.isAcceptableOrUnknown(
          data['next_of_kin_phone']!,
          _nextOfKinPhoneMeta,
        ),
      );
    }
    if (data.containsKey('national_id')) {
      context.handle(
        _nationalIdMeta,
        nationalId.isAcceptableOrUnknown(data['national_id']!, _nationalIdMeta),
      );
    }
    if (data.containsKey('consent_given')) {
      context.handle(
        _consentGivenMeta,
        consentGiven.isAcceptableOrUnknown(
          data['consent_given']!,
          _consentGivenMeta,
        ),
      );
    }
    if (data.containsKey('consent_at')) {
      context.handle(
        _consentAtMeta,
        consentAt.isAcceptableOrUnknown(data['consent_at']!, _consentAtMeta),
      );
    }
    if (data.containsKey('membership_type')) {
      context.handle(
        _membershipTypeMeta,
        membershipType.isAcceptableOrUnknown(
          data['membership_type']!,
          _membershipTypeMeta,
        ),
      );
    }
    if (data.containsKey('treasurer_notes')) {
      context.handle(
        _treasurerNotesMeta,
        treasurerNotes.isAcceptableOrUnknown(
          data['treasurer_notes']!,
          _treasurerNotesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Member map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Member(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      memberCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_code'],
      ),
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      groupName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_name'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_of_birth'],
      ),
      residentialAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}residential_address'],
      ),
      emergencyContactName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emergency_contact_name'],
      ),
      emergencyContactPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emergency_contact_phone'],
      ),
      membershipStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}membership_start_date'],
      ),
      occupation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occupation'],
      ),
      maritalStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marital_status'],
      ),
      nextOfKinName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_of_kin_name'],
      ),
      nextOfKinPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_of_kin_phone'],
      ),
      nationalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}national_id'],
      ),
      consentGiven: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}consent_given'],
      )!,
      consentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}consent_at'],
      ),
      membershipType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_type'],
      )!,
      treasurerNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}treasurer_notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }
}

class Member extends DataClass implements Insertable<Member> {
  final String id;
  final String? memberCode;
  final String fullName;
  final String? phone;
  final String? groupName;
  final String? email;
  final String? photoPath;
  final String? photoUrl;
  final String status;
  final bool isActive;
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
  final DateTime? consentAt;
  final String membershipType;
  final String? treasurerNotes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Member({
    required this.id,
    this.memberCode,
    required this.fullName,
    this.phone,
    this.groupName,
    this.email,
    this.photoPath,
    this.photoUrl,
    required this.status,
    required this.isActive,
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
    required this.consentGiven,
    this.consentAt,
    required this.membershipType,
    this.treasurerNotes,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || memberCode != null) {
      map['member_code'] = Variable<String>(memberCode);
    }
    map['full_name'] = Variable<String>(fullName);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || groupName != null) {
      map['group_name'] = Variable<String>(groupName);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    map['status'] = Variable<String>(status);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || dateOfBirth != null) {
      map['date_of_birth'] = Variable<DateTime>(dateOfBirth);
    }
    if (!nullToAbsent || residentialAddress != null) {
      map['residential_address'] = Variable<String>(residentialAddress);
    }
    if (!nullToAbsent || emergencyContactName != null) {
      map['emergency_contact_name'] = Variable<String>(emergencyContactName);
    }
    if (!nullToAbsent || emergencyContactPhone != null) {
      map['emergency_contact_phone'] = Variable<String>(emergencyContactPhone);
    }
    if (!nullToAbsent || membershipStartDate != null) {
      map['membership_start_date'] = Variable<DateTime>(membershipStartDate);
    }
    if (!nullToAbsent || occupation != null) {
      map['occupation'] = Variable<String>(occupation);
    }
    if (!nullToAbsent || maritalStatus != null) {
      map['marital_status'] = Variable<String>(maritalStatus);
    }
    if (!nullToAbsent || nextOfKinName != null) {
      map['next_of_kin_name'] = Variable<String>(nextOfKinName);
    }
    if (!nullToAbsent || nextOfKinPhone != null) {
      map['next_of_kin_phone'] = Variable<String>(nextOfKinPhone);
    }
    if (!nullToAbsent || nationalId != null) {
      map['national_id'] = Variable<String>(nationalId);
    }
    map['consent_given'] = Variable<bool>(consentGiven);
    if (!nullToAbsent || consentAt != null) {
      map['consent_at'] = Variable<DateTime>(consentAt);
    }
    map['membership_type'] = Variable<String>(membershipType);
    if (!nullToAbsent || treasurerNotes != null) {
      map['treasurer_notes'] = Variable<String>(treasurerNotes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      memberCode: memberCode == null && nullToAbsent
          ? const Value.absent()
          : Value(memberCode),
      fullName: Value(fullName),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      groupName: groupName == null && nullToAbsent
          ? const Value.absent()
          : Value(groupName),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      status: Value(status),
      isActive: Value(isActive),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      dateOfBirth: dateOfBirth == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOfBirth),
      residentialAddress: residentialAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(residentialAddress),
      emergencyContactName: emergencyContactName == null && nullToAbsent
          ? const Value.absent()
          : Value(emergencyContactName),
      emergencyContactPhone: emergencyContactPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(emergencyContactPhone),
      membershipStartDate: membershipStartDate == null && nullToAbsent
          ? const Value.absent()
          : Value(membershipStartDate),
      occupation: occupation == null && nullToAbsent
          ? const Value.absent()
          : Value(occupation),
      maritalStatus: maritalStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(maritalStatus),
      nextOfKinName: nextOfKinName == null && nullToAbsent
          ? const Value.absent()
          : Value(nextOfKinName),
      nextOfKinPhone: nextOfKinPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(nextOfKinPhone),
      nationalId: nationalId == null && nullToAbsent
          ? const Value.absent()
          : Value(nationalId),
      consentGiven: Value(consentGiven),
      consentAt: consentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(consentAt),
      membershipType: Value(membershipType),
      treasurerNotes: treasurerNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(treasurerNotes),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Member.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Member(
      id: serializer.fromJson<String>(json['id']),
      memberCode: serializer.fromJson<String?>(json['memberCode']),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone: serializer.fromJson<String?>(json['phone']),
      groupName: serializer.fromJson<String?>(json['groupName']),
      email: serializer.fromJson<String?>(json['email']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      status: serializer.fromJson<String>(json['status']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      gender: serializer.fromJson<String?>(json['gender']),
      dateOfBirth: serializer.fromJson<DateTime?>(json['dateOfBirth']),
      residentialAddress: serializer.fromJson<String?>(
        json['residentialAddress'],
      ),
      emergencyContactName: serializer.fromJson<String?>(
        json['emergencyContactName'],
      ),
      emergencyContactPhone: serializer.fromJson<String?>(
        json['emergencyContactPhone'],
      ),
      membershipStartDate: serializer.fromJson<DateTime?>(
        json['membershipStartDate'],
      ),
      occupation: serializer.fromJson<String?>(json['occupation']),
      maritalStatus: serializer.fromJson<String?>(json['maritalStatus']),
      nextOfKinName: serializer.fromJson<String?>(json['nextOfKinName']),
      nextOfKinPhone: serializer.fromJson<String?>(json['nextOfKinPhone']),
      nationalId: serializer.fromJson<String?>(json['nationalId']),
      consentGiven: serializer.fromJson<bool>(json['consentGiven']),
      consentAt: serializer.fromJson<DateTime?>(json['consentAt']),
      membershipType: serializer.fromJson<String>(json['membershipType']),
      treasurerNotes: serializer.fromJson<String?>(json['treasurerNotes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'memberCode': serializer.toJson<String?>(memberCode),
      'fullName': serializer.toJson<String>(fullName),
      'phone': serializer.toJson<String?>(phone),
      'groupName': serializer.toJson<String?>(groupName),
      'email': serializer.toJson<String?>(email),
      'photoPath': serializer.toJson<String?>(photoPath),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'status': serializer.toJson<String>(status),
      'isActive': serializer.toJson<bool>(isActive),
      'gender': serializer.toJson<String?>(gender),
      'dateOfBirth': serializer.toJson<DateTime?>(dateOfBirth),
      'residentialAddress': serializer.toJson<String?>(residentialAddress),
      'emergencyContactName': serializer.toJson<String?>(emergencyContactName),
      'emergencyContactPhone': serializer.toJson<String?>(
        emergencyContactPhone,
      ),
      'membershipStartDate': serializer.toJson<DateTime?>(membershipStartDate),
      'occupation': serializer.toJson<String?>(occupation),
      'maritalStatus': serializer.toJson<String?>(maritalStatus),
      'nextOfKinName': serializer.toJson<String?>(nextOfKinName),
      'nextOfKinPhone': serializer.toJson<String?>(nextOfKinPhone),
      'nationalId': serializer.toJson<String?>(nationalId),
      'consentGiven': serializer.toJson<bool>(consentGiven),
      'consentAt': serializer.toJson<DateTime?>(consentAt),
      'membershipType': serializer.toJson<String>(membershipType),
      'treasurerNotes': serializer.toJson<String?>(treasurerNotes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Member copyWith({
    String? id,
    Value<String?> memberCode = const Value.absent(),
    String? fullName,
    Value<String?> phone = const Value.absent(),
    Value<String?> groupName = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> photoUrl = const Value.absent(),
    String? status,
    bool? isActive,
    Value<String?> gender = const Value.absent(),
    Value<DateTime?> dateOfBirth = const Value.absent(),
    Value<String?> residentialAddress = const Value.absent(),
    Value<String?> emergencyContactName = const Value.absent(),
    Value<String?> emergencyContactPhone = const Value.absent(),
    Value<DateTime?> membershipStartDate = const Value.absent(),
    Value<String?> occupation = const Value.absent(),
    Value<String?> maritalStatus = const Value.absent(),
    Value<String?> nextOfKinName = const Value.absent(),
    Value<String?> nextOfKinPhone = const Value.absent(),
    Value<String?> nationalId = const Value.absent(),
    bool? consentGiven,
    Value<DateTime?> consentAt = const Value.absent(),
    String? membershipType,
    Value<String?> treasurerNotes = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Member(
    id: id ?? this.id,
    memberCode: memberCode.present ? memberCode.value : this.memberCode,
    fullName: fullName ?? this.fullName,
    phone: phone.present ? phone.value : this.phone,
    groupName: groupName.present ? groupName.value : this.groupName,
    email: email.present ? email.value : this.email,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
    status: status ?? this.status,
    isActive: isActive ?? this.isActive,
    gender: gender.present ? gender.value : this.gender,
    dateOfBirth: dateOfBirth.present ? dateOfBirth.value : this.dateOfBirth,
    residentialAddress: residentialAddress.present
        ? residentialAddress.value
        : this.residentialAddress,
    emergencyContactName: emergencyContactName.present
        ? emergencyContactName.value
        : this.emergencyContactName,
    emergencyContactPhone: emergencyContactPhone.present
        ? emergencyContactPhone.value
        : this.emergencyContactPhone,
    membershipStartDate: membershipStartDate.present
        ? membershipStartDate.value
        : this.membershipStartDate,
    occupation: occupation.present ? occupation.value : this.occupation,
    maritalStatus: maritalStatus.present
        ? maritalStatus.value
        : this.maritalStatus,
    nextOfKinName: nextOfKinName.present
        ? nextOfKinName.value
        : this.nextOfKinName,
    nextOfKinPhone: nextOfKinPhone.present
        ? nextOfKinPhone.value
        : this.nextOfKinPhone,
    nationalId: nationalId.present ? nationalId.value : this.nationalId,
    consentGiven: consentGiven ?? this.consentGiven,
    consentAt: consentAt.present ? consentAt.value : this.consentAt,
    membershipType: membershipType ?? this.membershipType,
    treasurerNotes: treasurerNotes.present
        ? treasurerNotes.value
        : this.treasurerNotes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Member copyWithCompanion(MembersCompanion data) {
    return Member(
      id: data.id.present ? data.id.value : this.id,
      memberCode: data.memberCode.present
          ? data.memberCode.value
          : this.memberCode,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone: data.phone.present ? data.phone.value : this.phone,
      groupName: data.groupName.present ? data.groupName.value : this.groupName,
      email: data.email.present ? data.email.value : this.email,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      status: data.status.present ? data.status.value : this.status,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      gender: data.gender.present ? data.gender.value : this.gender,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      residentialAddress: data.residentialAddress.present
          ? data.residentialAddress.value
          : this.residentialAddress,
      emergencyContactName: data.emergencyContactName.present
          ? data.emergencyContactName.value
          : this.emergencyContactName,
      emergencyContactPhone: data.emergencyContactPhone.present
          ? data.emergencyContactPhone.value
          : this.emergencyContactPhone,
      membershipStartDate: data.membershipStartDate.present
          ? data.membershipStartDate.value
          : this.membershipStartDate,
      occupation: data.occupation.present
          ? data.occupation.value
          : this.occupation,
      maritalStatus: data.maritalStatus.present
          ? data.maritalStatus.value
          : this.maritalStatus,
      nextOfKinName: data.nextOfKinName.present
          ? data.nextOfKinName.value
          : this.nextOfKinName,
      nextOfKinPhone: data.nextOfKinPhone.present
          ? data.nextOfKinPhone.value
          : this.nextOfKinPhone,
      nationalId: data.nationalId.present
          ? data.nationalId.value
          : this.nationalId,
      consentGiven: data.consentGiven.present
          ? data.consentGiven.value
          : this.consentGiven,
      consentAt: data.consentAt.present ? data.consentAt.value : this.consentAt,
      membershipType: data.membershipType.present
          ? data.membershipType.value
          : this.membershipType,
      treasurerNotes: data.treasurerNotes.present
          ? data.treasurerNotes.value
          : this.treasurerNotes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Member(')
          ..write('id: $id, ')
          ..write('memberCode: $memberCode, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('groupName: $groupName, ')
          ..write('email: $email, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('status: $status, ')
          ..write('isActive: $isActive, ')
          ..write('gender: $gender, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('residentialAddress: $residentialAddress, ')
          ..write('emergencyContactName: $emergencyContactName, ')
          ..write('emergencyContactPhone: $emergencyContactPhone, ')
          ..write('membershipStartDate: $membershipStartDate, ')
          ..write('occupation: $occupation, ')
          ..write('maritalStatus: $maritalStatus, ')
          ..write('nextOfKinName: $nextOfKinName, ')
          ..write('nextOfKinPhone: $nextOfKinPhone, ')
          ..write('nationalId: $nationalId, ')
          ..write('consentGiven: $consentGiven, ')
          ..write('consentAt: $consentAt, ')
          ..write('membershipType: $membershipType, ')
          ..write('treasurerNotes: $treasurerNotes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    memberCode,
    fullName,
    phone,
    groupName,
    email,
    photoPath,
    photoUrl,
    status,
    isActive,
    gender,
    dateOfBirth,
    residentialAddress,
    emergencyContactName,
    emergencyContactPhone,
    membershipStartDate,
    occupation,
    maritalStatus,
    nextOfKinName,
    nextOfKinPhone,
    nationalId,
    consentGiven,
    consentAt,
    membershipType,
    treasurerNotes,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Member &&
          other.id == this.id &&
          other.memberCode == this.memberCode &&
          other.fullName == this.fullName &&
          other.phone == this.phone &&
          other.groupName == this.groupName &&
          other.email == this.email &&
          other.photoPath == this.photoPath &&
          other.photoUrl == this.photoUrl &&
          other.status == this.status &&
          other.isActive == this.isActive &&
          other.gender == this.gender &&
          other.dateOfBirth == this.dateOfBirth &&
          other.residentialAddress == this.residentialAddress &&
          other.emergencyContactName == this.emergencyContactName &&
          other.emergencyContactPhone == this.emergencyContactPhone &&
          other.membershipStartDate == this.membershipStartDate &&
          other.occupation == this.occupation &&
          other.maritalStatus == this.maritalStatus &&
          other.nextOfKinName == this.nextOfKinName &&
          other.nextOfKinPhone == this.nextOfKinPhone &&
          other.nationalId == this.nationalId &&
          other.consentGiven == this.consentGiven &&
          other.consentAt == this.consentAt &&
          other.membershipType == this.membershipType &&
          other.treasurerNotes == this.treasurerNotes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MembersCompanion extends UpdateCompanion<Member> {
  final Value<String> id;
  final Value<String?> memberCode;
  final Value<String> fullName;
  final Value<String?> phone;
  final Value<String?> groupName;
  final Value<String?> email;
  final Value<String?> photoPath;
  final Value<String?> photoUrl;
  final Value<String> status;
  final Value<bool> isActive;
  final Value<String?> gender;
  final Value<DateTime?> dateOfBirth;
  final Value<String?> residentialAddress;
  final Value<String?> emergencyContactName;
  final Value<String?> emergencyContactPhone;
  final Value<DateTime?> membershipStartDate;
  final Value<String?> occupation;
  final Value<String?> maritalStatus;
  final Value<String?> nextOfKinName;
  final Value<String?> nextOfKinPhone;
  final Value<String?> nationalId;
  final Value<bool> consentGiven;
  final Value<DateTime?> consentAt;
  final Value<String> membershipType;
  final Value<String?> treasurerNotes;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.memberCode = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone = const Value.absent(),
    this.groupName = const Value.absent(),
    this.email = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.status = const Value.absent(),
    this.isActive = const Value.absent(),
    this.gender = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.residentialAddress = const Value.absent(),
    this.emergencyContactName = const Value.absent(),
    this.emergencyContactPhone = const Value.absent(),
    this.membershipStartDate = const Value.absent(),
    this.occupation = const Value.absent(),
    this.maritalStatus = const Value.absent(),
    this.nextOfKinName = const Value.absent(),
    this.nextOfKinPhone = const Value.absent(),
    this.nationalId = const Value.absent(),
    this.consentGiven = const Value.absent(),
    this.consentAt = const Value.absent(),
    this.membershipType = const Value.absent(),
    this.treasurerNotes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembersCompanion.insert({
    required String id,
    this.memberCode = const Value.absent(),
    required String fullName,
    this.phone = const Value.absent(),
    this.groupName = const Value.absent(),
    this.email = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.status = const Value.absent(),
    this.isActive = const Value.absent(),
    this.gender = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.residentialAddress = const Value.absent(),
    this.emergencyContactName = const Value.absent(),
    this.emergencyContactPhone = const Value.absent(),
    this.membershipStartDate = const Value.absent(),
    this.occupation = const Value.absent(),
    this.maritalStatus = const Value.absent(),
    this.nextOfKinName = const Value.absent(),
    this.nextOfKinPhone = const Value.absent(),
    this.nationalId = const Value.absent(),
    this.consentGiven = const Value.absent(),
    this.consentAt = const Value.absent(),
    this.membershipType = const Value.absent(),
    this.treasurerNotes = const Value.absent(),
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fullName = Value(fullName),
       createdAt = Value(createdAt);
  static Insertable<Member> custom({
    Expression<String>? id,
    Expression<String>? memberCode,
    Expression<String>? fullName,
    Expression<String>? phone,
    Expression<String>? groupName,
    Expression<String>? email,
    Expression<String>? photoPath,
    Expression<String>? photoUrl,
    Expression<String>? status,
    Expression<bool>? isActive,
    Expression<String>? gender,
    Expression<DateTime>? dateOfBirth,
    Expression<String>? residentialAddress,
    Expression<String>? emergencyContactName,
    Expression<String>? emergencyContactPhone,
    Expression<DateTime>? membershipStartDate,
    Expression<String>? occupation,
    Expression<String>? maritalStatus,
    Expression<String>? nextOfKinName,
    Expression<String>? nextOfKinPhone,
    Expression<String>? nationalId,
    Expression<bool>? consentGiven,
    Expression<DateTime>? consentAt,
    Expression<String>? membershipType,
    Expression<String>? treasurerNotes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberCode != null) 'member_code': memberCode,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (groupName != null) 'group_name': groupName,
      if (email != null) 'email': email,
      if (photoPath != null) 'photo_path': photoPath,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (status != null) 'status': status,
      if (isActive != null) 'is_active': isActive,
      if (gender != null) 'gender': gender,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (residentialAddress != null) 'residential_address': residentialAddress,
      if (emergencyContactName != null)
        'emergency_contact_name': emergencyContactName,
      if (emergencyContactPhone != null)
        'emergency_contact_phone': emergencyContactPhone,
      if (membershipStartDate != null)
        'membership_start_date': membershipStartDate,
      if (occupation != null) 'occupation': occupation,
      if (maritalStatus != null) 'marital_status': maritalStatus,
      if (nextOfKinName != null) 'next_of_kin_name': nextOfKinName,
      if (nextOfKinPhone != null) 'next_of_kin_phone': nextOfKinPhone,
      if (nationalId != null) 'national_id': nationalId,
      if (consentGiven != null) 'consent_given': consentGiven,
      if (consentAt != null) 'consent_at': consentAt,
      if (membershipType != null) 'membership_type': membershipType,
      if (treasurerNotes != null) 'treasurer_notes': treasurerNotes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembersCompanion copyWith({
    Value<String>? id,
    Value<String?>? memberCode,
    Value<String>? fullName,
    Value<String?>? phone,
    Value<String?>? groupName,
    Value<String?>? email,
    Value<String?>? photoPath,
    Value<String?>? photoUrl,
    Value<String>? status,
    Value<bool>? isActive,
    Value<String?>? gender,
    Value<DateTime?>? dateOfBirth,
    Value<String?>? residentialAddress,
    Value<String?>? emergencyContactName,
    Value<String?>? emergencyContactPhone,
    Value<DateTime?>? membershipStartDate,
    Value<String?>? occupation,
    Value<String?>? maritalStatus,
    Value<String?>? nextOfKinName,
    Value<String?>? nextOfKinPhone,
    Value<String?>? nationalId,
    Value<bool>? consentGiven,
    Value<DateTime?>? consentAt,
    Value<String>? membershipType,
    Value<String?>? treasurerNotes,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return MembersCompanion(
      id: id ?? this.id,
      memberCode: memberCode ?? this.memberCode,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      groupName: groupName ?? this.groupName,
      email: email ?? this.email,
      photoPath: photoPath ?? this.photoPath,
      photoUrl: photoUrl ?? this.photoUrl,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      residentialAddress: residentialAddress ?? this.residentialAddress,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      membershipStartDate: membershipStartDate ?? this.membershipStartDate,
      occupation: occupation ?? this.occupation,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      nextOfKinName: nextOfKinName ?? this.nextOfKinName,
      nextOfKinPhone: nextOfKinPhone ?? this.nextOfKinPhone,
      nationalId: nationalId ?? this.nationalId,
      consentGiven: consentGiven ?? this.consentGiven,
      consentAt: consentAt ?? this.consentAt,
      membershipType: membershipType ?? this.membershipType,
      treasurerNotes: treasurerNotes ?? this.treasurerNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (memberCode.present) {
      map['member_code'] = Variable<String>(memberCode.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (groupName.present) {
      map['group_name'] = Variable<String>(groupName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<DateTime>(dateOfBirth.value);
    }
    if (residentialAddress.present) {
      map['residential_address'] = Variable<String>(residentialAddress.value);
    }
    if (emergencyContactName.present) {
      map['emergency_contact_name'] = Variable<String>(
        emergencyContactName.value,
      );
    }
    if (emergencyContactPhone.present) {
      map['emergency_contact_phone'] = Variable<String>(
        emergencyContactPhone.value,
      );
    }
    if (membershipStartDate.present) {
      map['membership_start_date'] = Variable<DateTime>(
        membershipStartDate.value,
      );
    }
    if (occupation.present) {
      map['occupation'] = Variable<String>(occupation.value);
    }
    if (maritalStatus.present) {
      map['marital_status'] = Variable<String>(maritalStatus.value);
    }
    if (nextOfKinName.present) {
      map['next_of_kin_name'] = Variable<String>(nextOfKinName.value);
    }
    if (nextOfKinPhone.present) {
      map['next_of_kin_phone'] = Variable<String>(nextOfKinPhone.value);
    }
    if (nationalId.present) {
      map['national_id'] = Variable<String>(nationalId.value);
    }
    if (consentGiven.present) {
      map['consent_given'] = Variable<bool>(consentGiven.value);
    }
    if (consentAt.present) {
      map['consent_at'] = Variable<DateTime>(consentAt.value);
    }
    if (membershipType.present) {
      map['membership_type'] = Variable<String>(membershipType.value);
    }
    if (treasurerNotes.present) {
      map['treasurer_notes'] = Variable<String>(treasurerNotes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('memberCode: $memberCode, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('groupName: $groupName, ')
          ..write('email: $email, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('status: $status, ')
          ..write('isActive: $isActive, ')
          ..write('gender: $gender, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('residentialAddress: $residentialAddress, ')
          ..write('emergencyContactName: $emergencyContactName, ')
          ..write('emergencyContactPhone: $emergencyContactPhone, ')
          ..write('membershipStartDate: $membershipStartDate, ')
          ..write('occupation: $occupation, ')
          ..write('maritalStatus: $maritalStatus, ')
          ..write('nextOfKinName: $nextOfKinName, ')
          ..write('nextOfKinPhone: $nextOfKinPhone, ')
          ..write('nationalId: $nationalId, ')
          ..write('consentGiven: $consentGiven, ')
          ..write('consentAt: $consentAt, ')
          ..write('membershipType: $membershipType, ')
          ..write('treasurerNotes: $treasurerNotes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WelfarePaymentsTable extends WelfarePayments
    with TableInfo<$WelfarePaymentsTable, WelfarePayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WelfarePaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _welfareYearMeta = const VerificationMeta(
    'welfareYear',
  );
  @override
  late final GeneratedColumn<int> welfareYear = GeneratedColumn<int>(
    'welfare_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('paid'),
  );
  static const VerificationMeta _recordedByMeta = const VerificationMeta(
    'recordedBy',
  );
  @override
  late final GeneratedColumn<String> recordedBy = GeneratedColumn<String>(
    'recorded_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voidReasonMeta = const VerificationMeta(
    'voidReason',
  );
  @override
  late final GeneratedColumn<String> voidReason = GeneratedColumn<String>(
    'void_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    memberId,
    welfareYear,
    month,
    amount,
    status,
    recordedBy,
    voidReason,
    note,
    idempotencyKey,
    paidAt,
    createdAt,
    updatedAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'welfare_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<WelfarePayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('welfare_year')) {
      context.handle(
        _welfareYearMeta,
        welfareYear.isAcceptableOrUnknown(
          data['welfare_year']!,
          _welfareYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_welfareYearMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('recorded_by')) {
      context.handle(
        _recordedByMeta,
        recordedBy.isAcceptableOrUnknown(data['recorded_by']!, _recordedByMeta),
      );
    }
    if (data.containsKey('void_reason')) {
      context.handle(
        _voidReasonMeta,
        voidReason.isAcceptableOrUnknown(data['void_reason']!, _voidReasonMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    } else if (isInserting) {
      context.missing(_paidAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WelfarePayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WelfarePayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      welfareYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}welfare_year'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      recordedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by'],
      ),
      voidReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}void_reason'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      ),
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $WelfarePaymentsTable createAlias(String alias) {
    return $WelfarePaymentsTable(attachedDatabase, alias);
  }
}

class WelfarePayment extends DataClass implements Insertable<WelfarePayment> {
  final String id;
  final String memberId;
  final int welfareYear;
  final int month;
  final double amount;
  final String status;
  final String? recordedBy;
  final String? voidReason;
  final String? note;
  final String? idempotencyKey;
  final DateTime paidAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool synced;
  const WelfarePayment({
    required this.id,
    required this.memberId,
    required this.welfareYear,
    required this.month,
    required this.amount,
    required this.status,
    this.recordedBy,
    this.voidReason,
    this.note,
    this.idempotencyKey,
    required this.paidAt,
    this.createdAt,
    this.updatedAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['member_id'] = Variable<String>(memberId);
    map['welfare_year'] = Variable<int>(welfareYear);
    map['month'] = Variable<int>(month);
    map['amount'] = Variable<double>(amount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || recordedBy != null) {
      map['recorded_by'] = Variable<String>(recordedBy);
    }
    if (!nullToAbsent || voidReason != null) {
      map['void_reason'] = Variable<String>(voidReason);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || idempotencyKey != null) {
      map['idempotency_key'] = Variable<String>(idempotencyKey);
    }
    map['paid_at'] = Variable<DateTime>(paidAt);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  WelfarePaymentsCompanion toCompanion(bool nullToAbsent) {
    return WelfarePaymentsCompanion(
      id: Value(id),
      memberId: Value(memberId),
      welfareYear: Value(welfareYear),
      month: Value(month),
      amount: Value(amount),
      status: Value(status),
      recordedBy: recordedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedBy),
      voidReason: voidReason == null && nullToAbsent
          ? const Value.absent()
          : Value(voidReason),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      idempotencyKey: idempotencyKey == null && nullToAbsent
          ? const Value.absent()
          : Value(idempotencyKey),
      paidAt: Value(paidAt),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      synced: Value(synced),
    );
  }

  factory WelfarePayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WelfarePayment(
      id: serializer.fromJson<String>(json['id']),
      memberId: serializer.fromJson<String>(json['memberId']),
      welfareYear: serializer.fromJson<int>(json['welfareYear']),
      month: serializer.fromJson<int>(json['month']),
      amount: serializer.fromJson<double>(json['amount']),
      status: serializer.fromJson<String>(json['status']),
      recordedBy: serializer.fromJson<String?>(json['recordedBy']),
      voidReason: serializer.fromJson<String?>(json['voidReason']),
      note: serializer.fromJson<String?>(json['note']),
      idempotencyKey: serializer.fromJson<String?>(json['idempotencyKey']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'memberId': serializer.toJson<String>(memberId),
      'welfareYear': serializer.toJson<int>(welfareYear),
      'month': serializer.toJson<int>(month),
      'amount': serializer.toJson<double>(amount),
      'status': serializer.toJson<String>(status),
      'recordedBy': serializer.toJson<String?>(recordedBy),
      'voidReason': serializer.toJson<String?>(voidReason),
      'note': serializer.toJson<String?>(note),
      'idempotencyKey': serializer.toJson<String?>(idempotencyKey),
      'paidAt': serializer.toJson<DateTime>(paidAt),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  WelfarePayment copyWith({
    String? id,
    String? memberId,
    int? welfareYear,
    int? month,
    double? amount,
    String? status,
    Value<String?> recordedBy = const Value.absent(),
    Value<String?> voidReason = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> idempotencyKey = const Value.absent(),
    DateTime? paidAt,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    bool? synced,
  }) => WelfarePayment(
    id: id ?? this.id,
    memberId: memberId ?? this.memberId,
    welfareYear: welfareYear ?? this.welfareYear,
    month: month ?? this.month,
    amount: amount ?? this.amount,
    status: status ?? this.status,
    recordedBy: recordedBy.present ? recordedBy.value : this.recordedBy,
    voidReason: voidReason.present ? voidReason.value : this.voidReason,
    note: note.present ? note.value : this.note,
    idempotencyKey: idempotencyKey.present
        ? idempotencyKey.value
        : this.idempotencyKey,
    paidAt: paidAt ?? this.paidAt,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    synced: synced ?? this.synced,
  );
  WelfarePayment copyWithCompanion(WelfarePaymentsCompanion data) {
    return WelfarePayment(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      welfareYear: data.welfareYear.present
          ? data.welfareYear.value
          : this.welfareYear,
      month: data.month.present ? data.month.value : this.month,
      amount: data.amount.present ? data.amount.value : this.amount,
      status: data.status.present ? data.status.value : this.status,
      recordedBy: data.recordedBy.present
          ? data.recordedBy.value
          : this.recordedBy,
      voidReason: data.voidReason.present
          ? data.voidReason.value
          : this.voidReason,
      note: data.note.present ? data.note.value : this.note,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WelfarePayment(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('welfareYear: $welfareYear, ')
          ..write('month: $month, ')
          ..write('amount: $amount, ')
          ..write('status: $status, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('voidReason: $voidReason, ')
          ..write('note: $note, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('paidAt: $paidAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    memberId,
    welfareYear,
    month,
    amount,
    status,
    recordedBy,
    voidReason,
    note,
    idempotencyKey,
    paidAt,
    createdAt,
    updatedAt,
    synced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WelfarePayment &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.welfareYear == this.welfareYear &&
          other.month == this.month &&
          other.amount == this.amount &&
          other.status == this.status &&
          other.recordedBy == this.recordedBy &&
          other.voidReason == this.voidReason &&
          other.note == this.note &&
          other.idempotencyKey == this.idempotencyKey &&
          other.paidAt == this.paidAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.synced == this.synced);
}

class WelfarePaymentsCompanion extends UpdateCompanion<WelfarePayment> {
  final Value<String> id;
  final Value<String> memberId;
  final Value<int> welfareYear;
  final Value<int> month;
  final Value<double> amount;
  final Value<String> status;
  final Value<String?> recordedBy;
  final Value<String?> voidReason;
  final Value<String?> note;
  final Value<String?> idempotencyKey;
  final Value<DateTime> paidAt;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<bool> synced;
  final Value<int> rowid;
  const WelfarePaymentsCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.welfareYear = const Value.absent(),
    this.month = const Value.absent(),
    this.amount = const Value.absent(),
    this.status = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.note = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WelfarePaymentsCompanion.insert({
    required String id,
    required String memberId,
    required int welfareYear,
    this.month = const Value.absent(),
    this.amount = const Value.absent(),
    this.status = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.note = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    required DateTime paidAt,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       memberId = Value(memberId),
       welfareYear = Value(welfareYear),
       paidAt = Value(paidAt);
  static Insertable<WelfarePayment> custom({
    Expression<String>? id,
    Expression<String>? memberId,
    Expression<int>? welfareYear,
    Expression<int>? month,
    Expression<double>? amount,
    Expression<String>? status,
    Expression<String>? recordedBy,
    Expression<String>? voidReason,
    Expression<String>? note,
    Expression<String>? idempotencyKey,
    Expression<DateTime>? paidAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (welfareYear != null) 'welfare_year': welfareYear,
      if (month != null) 'month': month,
      if (amount != null) 'amount': amount,
      if (status != null) 'status': status,
      if (recordedBy != null) 'recorded_by': recordedBy,
      if (voidReason != null) 'void_reason': voidReason,
      if (note != null) 'note': note,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (paidAt != null) 'paid_at': paidAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WelfarePaymentsCompanion copyWith({
    Value<String>? id,
    Value<String>? memberId,
    Value<int>? welfareYear,
    Value<int>? month,
    Value<double>? amount,
    Value<String>? status,
    Value<String?>? recordedBy,
    Value<String?>? voidReason,
    Value<String?>? note,
    Value<String?>? idempotencyKey,
    Value<DateTime>? paidAt,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<bool>? synced,
    Value<int>? rowid,
  }) {
    return WelfarePaymentsCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      welfareYear: welfareYear ?? this.welfareYear,
      month: month ?? this.month,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      recordedBy: recordedBy ?? this.recordedBy,
      voidReason: voidReason ?? this.voidReason,
      note: note ?? this.note,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      paidAt: paidAt ?? this.paidAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (welfareYear.present) {
      map['welfare_year'] = Variable<int>(welfareYear.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (recordedBy.present) {
      map['recorded_by'] = Variable<String>(recordedBy.value);
    }
    if (voidReason.present) {
      map['void_reason'] = Variable<String>(voidReason.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WelfarePaymentsCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('welfareYear: $welfareYear, ')
          ..write('month: $month, ')
          ..write('amount: $amount, ')
          ..write('status: $status, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('voidReason: $voidReason, ')
          ..write('note: $note, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('paidAt: $paidAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WelfareSettingsTable extends WelfareSettings
    with TableInfo<$WelfareSettingsTable, WelfareSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WelfareSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyAmountMeta = const VerificationMeta(
    'monthlyAmount',
  );
  @override
  late final GeneratedColumn<double> monthlyAmount = GeneratedColumn<double>(
    'monthly_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _annualTargetMeta = const VerificationMeta(
    'annualTarget',
  );
  @override
  late final GeneratedColumn<double> annualTarget = GeneratedColumn<double>(
    'annual_target',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carryOverUnpaidMeta = const VerificationMeta(
    'carryOverUnpaid',
  );
  @override
  late final GeneratedColumn<bool> carryOverUnpaid = GeneratedColumn<bool>(
    'carry_over_unpaid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("carry_over_unpaid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _registrationLinkActiveMeta =
      const VerificationMeta('registrationLinkActive');
  @override
  late final GeneratedColumn<bool> registrationLinkActive =
      GeneratedColumn<bool>(
        'registration_link_active',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("registration_link_active" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _configuredAtMeta = const VerificationMeta(
    'configuredAt',
  );
  @override
  late final GeneratedColumn<DateTime> configuredAt = GeneratedColumn<DateTime>(
    'configured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    year,
    monthlyAmount,
    annualTarget,
    carryOverUnpaid,
    registrationLinkActive,
    configuredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'welfare_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<WelfareSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('monthly_amount')) {
      context.handle(
        _monthlyAmountMeta,
        monthlyAmount.isAcceptableOrUnknown(
          data['monthly_amount']!,
          _monthlyAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyAmountMeta);
    }
    if (data.containsKey('annual_target')) {
      context.handle(
        _annualTargetMeta,
        annualTarget.isAcceptableOrUnknown(
          data['annual_target']!,
          _annualTargetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_annualTargetMeta);
    }
    if (data.containsKey('carry_over_unpaid')) {
      context.handle(
        _carryOverUnpaidMeta,
        carryOverUnpaid.isAcceptableOrUnknown(
          data['carry_over_unpaid']!,
          _carryOverUnpaidMeta,
        ),
      );
    }
    if (data.containsKey('registration_link_active')) {
      context.handle(
        _registrationLinkActiveMeta,
        registrationLinkActive.isAcceptableOrUnknown(
          data['registration_link_active']!,
          _registrationLinkActiveMeta,
        ),
      );
    }
    if (data.containsKey('configured_at')) {
      context.handle(
        _configuredAtMeta,
        configuredAt.isAcceptableOrUnknown(
          data['configured_at']!,
          _configuredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_configuredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {year};
  @override
  WelfareSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WelfareSetting(
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      monthlyAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_amount'],
      )!,
      annualTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}annual_target'],
      )!,
      carryOverUnpaid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}carry_over_unpaid'],
      )!,
      registrationLinkActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}registration_link_active'],
      )!,
      configuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}configured_at'],
      )!,
    );
  }

  @override
  $WelfareSettingsTable createAlias(String alias) {
    return $WelfareSettingsTable(attachedDatabase, alias);
  }
}

class WelfareSetting extends DataClass implements Insertable<WelfareSetting> {
  final int year;
  final double monthlyAmount;
  final double annualTarget;
  final bool carryOverUnpaid;
  final bool registrationLinkActive;
  final DateTime configuredAt;
  const WelfareSetting({
    required this.year,
    required this.monthlyAmount,
    required this.annualTarget,
    required this.carryOverUnpaid,
    required this.registrationLinkActive,
    required this.configuredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['year'] = Variable<int>(year);
    map['monthly_amount'] = Variable<double>(monthlyAmount);
    map['annual_target'] = Variable<double>(annualTarget);
    map['carry_over_unpaid'] = Variable<bool>(carryOverUnpaid);
    map['registration_link_active'] = Variable<bool>(registrationLinkActive);
    map['configured_at'] = Variable<DateTime>(configuredAt);
    return map;
  }

  WelfareSettingsCompanion toCompanion(bool nullToAbsent) {
    return WelfareSettingsCompanion(
      year: Value(year),
      monthlyAmount: Value(monthlyAmount),
      annualTarget: Value(annualTarget),
      carryOverUnpaid: Value(carryOverUnpaid),
      registrationLinkActive: Value(registrationLinkActive),
      configuredAt: Value(configuredAt),
    );
  }

  factory WelfareSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WelfareSetting(
      year: serializer.fromJson<int>(json['year']),
      monthlyAmount: serializer.fromJson<double>(json['monthlyAmount']),
      annualTarget: serializer.fromJson<double>(json['annualTarget']),
      carryOverUnpaid: serializer.fromJson<bool>(json['carryOverUnpaid']),
      registrationLinkActive: serializer.fromJson<bool>(
        json['registrationLinkActive'],
      ),
      configuredAt: serializer.fromJson<DateTime>(json['configuredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'year': serializer.toJson<int>(year),
      'monthlyAmount': serializer.toJson<double>(monthlyAmount),
      'annualTarget': serializer.toJson<double>(annualTarget),
      'carryOverUnpaid': serializer.toJson<bool>(carryOverUnpaid),
      'registrationLinkActive': serializer.toJson<bool>(registrationLinkActive),
      'configuredAt': serializer.toJson<DateTime>(configuredAt),
    };
  }

  WelfareSetting copyWith({
    int? year,
    double? monthlyAmount,
    double? annualTarget,
    bool? carryOverUnpaid,
    bool? registrationLinkActive,
    DateTime? configuredAt,
  }) => WelfareSetting(
    year: year ?? this.year,
    monthlyAmount: monthlyAmount ?? this.monthlyAmount,
    annualTarget: annualTarget ?? this.annualTarget,
    carryOverUnpaid: carryOverUnpaid ?? this.carryOverUnpaid,
    registrationLinkActive:
        registrationLinkActive ?? this.registrationLinkActive,
    configuredAt: configuredAt ?? this.configuredAt,
  );
  WelfareSetting copyWithCompanion(WelfareSettingsCompanion data) {
    return WelfareSetting(
      year: data.year.present ? data.year.value : this.year,
      monthlyAmount: data.monthlyAmount.present
          ? data.monthlyAmount.value
          : this.monthlyAmount,
      annualTarget: data.annualTarget.present
          ? data.annualTarget.value
          : this.annualTarget,
      carryOverUnpaid: data.carryOverUnpaid.present
          ? data.carryOverUnpaid.value
          : this.carryOverUnpaid,
      registrationLinkActive: data.registrationLinkActive.present
          ? data.registrationLinkActive.value
          : this.registrationLinkActive,
      configuredAt: data.configuredAt.present
          ? data.configuredAt.value
          : this.configuredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WelfareSetting(')
          ..write('year: $year, ')
          ..write('monthlyAmount: $monthlyAmount, ')
          ..write('annualTarget: $annualTarget, ')
          ..write('carryOverUnpaid: $carryOverUnpaid, ')
          ..write('registrationLinkActive: $registrationLinkActive, ')
          ..write('configuredAt: $configuredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    year,
    monthlyAmount,
    annualTarget,
    carryOverUnpaid,
    registrationLinkActive,
    configuredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WelfareSetting &&
          other.year == this.year &&
          other.monthlyAmount == this.monthlyAmount &&
          other.annualTarget == this.annualTarget &&
          other.carryOverUnpaid == this.carryOverUnpaid &&
          other.registrationLinkActive == this.registrationLinkActive &&
          other.configuredAt == this.configuredAt);
}

class WelfareSettingsCompanion extends UpdateCompanion<WelfareSetting> {
  final Value<int> year;
  final Value<double> monthlyAmount;
  final Value<double> annualTarget;
  final Value<bool> carryOverUnpaid;
  final Value<bool> registrationLinkActive;
  final Value<DateTime> configuredAt;
  const WelfareSettingsCompanion({
    this.year = const Value.absent(),
    this.monthlyAmount = const Value.absent(),
    this.annualTarget = const Value.absent(),
    this.carryOverUnpaid = const Value.absent(),
    this.registrationLinkActive = const Value.absent(),
    this.configuredAt = const Value.absent(),
  });
  WelfareSettingsCompanion.insert({
    this.year = const Value.absent(),
    required double monthlyAmount,
    required double annualTarget,
    this.carryOverUnpaid = const Value.absent(),
    this.registrationLinkActive = const Value.absent(),
    required DateTime configuredAt,
  }) : monthlyAmount = Value(monthlyAmount),
       annualTarget = Value(annualTarget),
       configuredAt = Value(configuredAt);
  static Insertable<WelfareSetting> custom({
    Expression<int>? year,
    Expression<double>? monthlyAmount,
    Expression<double>? annualTarget,
    Expression<bool>? carryOverUnpaid,
    Expression<bool>? registrationLinkActive,
    Expression<DateTime>? configuredAt,
  }) {
    return RawValuesInsertable({
      if (year != null) 'year': year,
      if (monthlyAmount != null) 'monthly_amount': monthlyAmount,
      if (annualTarget != null) 'annual_target': annualTarget,
      if (carryOverUnpaid != null) 'carry_over_unpaid': carryOverUnpaid,
      if (registrationLinkActive != null)
        'registration_link_active': registrationLinkActive,
      if (configuredAt != null) 'configured_at': configuredAt,
    });
  }

  WelfareSettingsCompanion copyWith({
    Value<int>? year,
    Value<double>? monthlyAmount,
    Value<double>? annualTarget,
    Value<bool>? carryOverUnpaid,
    Value<bool>? registrationLinkActive,
    Value<DateTime>? configuredAt,
  }) {
    return WelfareSettingsCompanion(
      year: year ?? this.year,
      monthlyAmount: monthlyAmount ?? this.monthlyAmount,
      annualTarget: annualTarget ?? this.annualTarget,
      carryOverUnpaid: carryOverUnpaid ?? this.carryOverUnpaid,
      registrationLinkActive:
          registrationLinkActive ?? this.registrationLinkActive,
      configuredAt: configuredAt ?? this.configuredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (monthlyAmount.present) {
      map['monthly_amount'] = Variable<double>(monthlyAmount.value);
    }
    if (annualTarget.present) {
      map['annual_target'] = Variable<double>(annualTarget.value);
    }
    if (carryOverUnpaid.present) {
      map['carry_over_unpaid'] = Variable<bool>(carryOverUnpaid.value);
    }
    if (registrationLinkActive.present) {
      map['registration_link_active'] = Variable<bool>(
        registrationLinkActive.value,
      );
    }
    if (configuredAt.present) {
      map['configured_at'] = Variable<DateTime>(configuredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WelfareSettingsCompanion(')
          ..write('year: $year, ')
          ..write('monthlyAmount: $monthlyAmount, ')
          ..write('annualTarget: $annualTarget, ')
          ..write('carryOverUnpaid: $carryOverUnpaid, ')
          ..write('registrationLinkActive: $registrationLinkActive, ')
          ..write('configuredAt: $configuredAt')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    operation,
    payload,
    createdAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxItem extends DataClass implements Insertable<SyncOutboxItem> {
  final String id;
  final String entityType;
  final String entityId;
  final String operation;
  final String payload;
  final DateTime createdAt;
  final bool synced;
  const SyncOutboxItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.createdAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payload: Value(payload),
      createdAt: Value(createdAt),
      synced: Value(synced),
    );
  }

  factory SyncOutboxItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxItem(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  SyncOutboxItem copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? operation,
    String? payload,
    DateTime? createdAt,
    bool? synced,
  }) => SyncOutboxItem(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operation: operation ?? this.operation,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );
  SyncOutboxItem copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxItem(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxItem(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    operation,
    payload,
    createdAt,
    synced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxItem &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.synced == this.synced);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxItem> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<bool> synced;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String operation,
    required String payload,
    required DateTime createdAt,
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       operation = Value(operation),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxItem> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operation,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<bool>? synced,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WelfareReconciliationsTable extends WelfareReconciliations
    with TableInfo<$WelfareReconciliationsTable, WelfareReconciliation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WelfareReconciliationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedTotalMeta = const VerificationMeta(
    'recordedTotal',
  );
  @override
  late final GeneratedColumn<double> recordedTotal = GeneratedColumn<double>(
    'recorded_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _countedCashMeta = const VerificationMeta(
    'countedCash',
  );
  @override
  late final GeneratedColumn<double> countedCash = GeneratedColumn<double>(
    'counted_cash',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _countedMomoMeta = const VerificationMeta(
    'countedMomo',
  );
  @override
  late final GeneratedColumn<double> countedMomo = GeneratedColumn<double>(
    'counted_momo',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _countedOtherMeta = const VerificationMeta(
    'countedOther',
  );
  @override
  late final GeneratedColumn<double> countedOther = GeneratedColumn<double>(
    'counted_other',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _countedTotalMeta = const VerificationMeta(
    'countedTotal',
  );
  @override
  late final GeneratedColumn<double> countedTotal = GeneratedColumn<double>(
    'counted_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _differenceMeta = const VerificationMeta(
    'difference',
  );
  @override
  late final GeneratedColumn<double> difference = GeneratedColumn<double>(
    'difference',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('reconciled'),
  );
  static const VerificationMeta _reconciledByMeta = const VerificationMeta(
    'reconciledBy',
  );
  @override
  late final GeneratedColumn<String> reconciledBy = GeneratedColumn<String>(
    'reconciled_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reconciledAtMeta = const VerificationMeta(
    'reconciledAt',
  );
  @override
  late final GeneratedColumn<DateTime> reconciledAt = GeneratedColumn<DateTime>(
    'reconciled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    year,
    month,
    recordedTotal,
    countedCash,
    countedMomo,
    countedOther,
    countedTotal,
    difference,
    note,
    status,
    reconciledBy,
    reconciledAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'welfare_reconciliations';
  @override
  VerificationContext validateIntegrity(
    Insertable<WelfareReconciliation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('recorded_total')) {
      context.handle(
        _recordedTotalMeta,
        recordedTotal.isAcceptableOrUnknown(
          data['recorded_total']!,
          _recordedTotalMeta,
        ),
      );
    }
    if (data.containsKey('counted_cash')) {
      context.handle(
        _countedCashMeta,
        countedCash.isAcceptableOrUnknown(
          data['counted_cash']!,
          _countedCashMeta,
        ),
      );
    }
    if (data.containsKey('counted_momo')) {
      context.handle(
        _countedMomoMeta,
        countedMomo.isAcceptableOrUnknown(
          data['counted_momo']!,
          _countedMomoMeta,
        ),
      );
    }
    if (data.containsKey('counted_other')) {
      context.handle(
        _countedOtherMeta,
        countedOther.isAcceptableOrUnknown(
          data['counted_other']!,
          _countedOtherMeta,
        ),
      );
    }
    if (data.containsKey('counted_total')) {
      context.handle(
        _countedTotalMeta,
        countedTotal.isAcceptableOrUnknown(
          data['counted_total']!,
          _countedTotalMeta,
        ),
      );
    }
    if (data.containsKey('difference')) {
      context.handle(
        _differenceMeta,
        difference.isAcceptableOrUnknown(data['difference']!, _differenceMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('reconciled_by')) {
      context.handle(
        _reconciledByMeta,
        reconciledBy.isAcceptableOrUnknown(
          data['reconciled_by']!,
          _reconciledByMeta,
        ),
      );
    }
    if (data.containsKey('reconciled_at')) {
      context.handle(
        _reconciledAtMeta,
        reconciledAt.isAcceptableOrUnknown(
          data['reconciled_at']!,
          _reconciledAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {year, month};
  @override
  WelfareReconciliation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WelfareReconciliation(
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      recordedTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}recorded_total'],
      )!,
      countedCash: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}counted_cash'],
      )!,
      countedMomo: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}counted_momo'],
      )!,
      countedOther: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}counted_other'],
      )!,
      countedTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}counted_total'],
      )!,
      difference: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difference'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      reconciledBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reconciled_by'],
      ),
      reconciledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reconciled_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WelfareReconciliationsTable createAlias(String alias) {
    return $WelfareReconciliationsTable(attachedDatabase, alias);
  }
}

class WelfareReconciliation extends DataClass
    implements Insertable<WelfareReconciliation> {
  final int year;
  final int month;
  final double recordedTotal;
  final double countedCash;
  final double countedMomo;
  final double countedOther;
  final double countedTotal;
  final double difference;
  final String? note;
  final String status;
  final String? reconciledBy;
  final DateTime? reconciledAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WelfareReconciliation({
    required this.year,
    required this.month,
    required this.recordedTotal,
    required this.countedCash,
    required this.countedMomo,
    required this.countedOther,
    required this.countedTotal,
    required this.difference,
    this.note,
    required this.status,
    this.reconciledBy,
    this.reconciledAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['year'] = Variable<int>(year);
    map['month'] = Variable<int>(month);
    map['recorded_total'] = Variable<double>(recordedTotal);
    map['counted_cash'] = Variable<double>(countedCash);
    map['counted_momo'] = Variable<double>(countedMomo);
    map['counted_other'] = Variable<double>(countedOther);
    map['counted_total'] = Variable<double>(countedTotal);
    map['difference'] = Variable<double>(difference);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || reconciledBy != null) {
      map['reconciled_by'] = Variable<String>(reconciledBy);
    }
    if (!nullToAbsent || reconciledAt != null) {
      map['reconciled_at'] = Variable<DateTime>(reconciledAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WelfareReconciliationsCompanion toCompanion(bool nullToAbsent) {
    return WelfareReconciliationsCompanion(
      year: Value(year),
      month: Value(month),
      recordedTotal: Value(recordedTotal),
      countedCash: Value(countedCash),
      countedMomo: Value(countedMomo),
      countedOther: Value(countedOther),
      countedTotal: Value(countedTotal),
      difference: Value(difference),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      status: Value(status),
      reconciledBy: reconciledBy == null && nullToAbsent
          ? const Value.absent()
          : Value(reconciledBy),
      reconciledAt: reconciledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reconciledAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WelfareReconciliation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WelfareReconciliation(
      year: serializer.fromJson<int>(json['year']),
      month: serializer.fromJson<int>(json['month']),
      recordedTotal: serializer.fromJson<double>(json['recordedTotal']),
      countedCash: serializer.fromJson<double>(json['countedCash']),
      countedMomo: serializer.fromJson<double>(json['countedMomo']),
      countedOther: serializer.fromJson<double>(json['countedOther']),
      countedTotal: serializer.fromJson<double>(json['countedTotal']),
      difference: serializer.fromJson<double>(json['difference']),
      note: serializer.fromJson<String?>(json['note']),
      status: serializer.fromJson<String>(json['status']),
      reconciledBy: serializer.fromJson<String?>(json['reconciledBy']),
      reconciledAt: serializer.fromJson<DateTime?>(json['reconciledAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'year': serializer.toJson<int>(year),
      'month': serializer.toJson<int>(month),
      'recordedTotal': serializer.toJson<double>(recordedTotal),
      'countedCash': serializer.toJson<double>(countedCash),
      'countedMomo': serializer.toJson<double>(countedMomo),
      'countedOther': serializer.toJson<double>(countedOther),
      'countedTotal': serializer.toJson<double>(countedTotal),
      'difference': serializer.toJson<double>(difference),
      'note': serializer.toJson<String?>(note),
      'status': serializer.toJson<String>(status),
      'reconciledBy': serializer.toJson<String?>(reconciledBy),
      'reconciledAt': serializer.toJson<DateTime?>(reconciledAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WelfareReconciliation copyWith({
    int? year,
    int? month,
    double? recordedTotal,
    double? countedCash,
    double? countedMomo,
    double? countedOther,
    double? countedTotal,
    double? difference,
    Value<String?> note = const Value.absent(),
    String? status,
    Value<String?> reconciledBy = const Value.absent(),
    Value<DateTime?> reconciledAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WelfareReconciliation(
    year: year ?? this.year,
    month: month ?? this.month,
    recordedTotal: recordedTotal ?? this.recordedTotal,
    countedCash: countedCash ?? this.countedCash,
    countedMomo: countedMomo ?? this.countedMomo,
    countedOther: countedOther ?? this.countedOther,
    countedTotal: countedTotal ?? this.countedTotal,
    difference: difference ?? this.difference,
    note: note.present ? note.value : this.note,
    status: status ?? this.status,
    reconciledBy: reconciledBy.present ? reconciledBy.value : this.reconciledBy,
    reconciledAt: reconciledAt.present ? reconciledAt.value : this.reconciledAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WelfareReconciliation copyWithCompanion(
    WelfareReconciliationsCompanion data,
  ) {
    return WelfareReconciliation(
      year: data.year.present ? data.year.value : this.year,
      month: data.month.present ? data.month.value : this.month,
      recordedTotal: data.recordedTotal.present
          ? data.recordedTotal.value
          : this.recordedTotal,
      countedCash: data.countedCash.present
          ? data.countedCash.value
          : this.countedCash,
      countedMomo: data.countedMomo.present
          ? data.countedMomo.value
          : this.countedMomo,
      countedOther: data.countedOther.present
          ? data.countedOther.value
          : this.countedOther,
      countedTotal: data.countedTotal.present
          ? data.countedTotal.value
          : this.countedTotal,
      difference: data.difference.present
          ? data.difference.value
          : this.difference,
      note: data.note.present ? data.note.value : this.note,
      status: data.status.present ? data.status.value : this.status,
      reconciledBy: data.reconciledBy.present
          ? data.reconciledBy.value
          : this.reconciledBy,
      reconciledAt: data.reconciledAt.present
          ? data.reconciledAt.value
          : this.reconciledAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WelfareReconciliation(')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('recordedTotal: $recordedTotal, ')
          ..write('countedCash: $countedCash, ')
          ..write('countedMomo: $countedMomo, ')
          ..write('countedOther: $countedOther, ')
          ..write('countedTotal: $countedTotal, ')
          ..write('difference: $difference, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('reconciledBy: $reconciledBy, ')
          ..write('reconciledAt: $reconciledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    year,
    month,
    recordedTotal,
    countedCash,
    countedMomo,
    countedOther,
    countedTotal,
    difference,
    note,
    status,
    reconciledBy,
    reconciledAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WelfareReconciliation &&
          other.year == this.year &&
          other.month == this.month &&
          other.recordedTotal == this.recordedTotal &&
          other.countedCash == this.countedCash &&
          other.countedMomo == this.countedMomo &&
          other.countedOther == this.countedOther &&
          other.countedTotal == this.countedTotal &&
          other.difference == this.difference &&
          other.note == this.note &&
          other.status == this.status &&
          other.reconciledBy == this.reconciledBy &&
          other.reconciledAt == this.reconciledAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WelfareReconciliationsCompanion
    extends UpdateCompanion<WelfareReconciliation> {
  final Value<int> year;
  final Value<int> month;
  final Value<double> recordedTotal;
  final Value<double> countedCash;
  final Value<double> countedMomo;
  final Value<double> countedOther;
  final Value<double> countedTotal;
  final Value<double> difference;
  final Value<String?> note;
  final Value<String> status;
  final Value<String?> reconciledBy;
  final Value<DateTime?> reconciledAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WelfareReconciliationsCompanion({
    this.year = const Value.absent(),
    this.month = const Value.absent(),
    this.recordedTotal = const Value.absent(),
    this.countedCash = const Value.absent(),
    this.countedMomo = const Value.absent(),
    this.countedOther = const Value.absent(),
    this.countedTotal = const Value.absent(),
    this.difference = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.reconciledBy = const Value.absent(),
    this.reconciledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WelfareReconciliationsCompanion.insert({
    required int year,
    required int month,
    this.recordedTotal = const Value.absent(),
    this.countedCash = const Value.absent(),
    this.countedMomo = const Value.absent(),
    this.countedOther = const Value.absent(),
    this.countedTotal = const Value.absent(),
    this.difference = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.reconciledBy = const Value.absent(),
    this.reconciledAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : year = Value(year),
       month = Value(month),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WelfareReconciliation> custom({
    Expression<int>? year,
    Expression<int>? month,
    Expression<double>? recordedTotal,
    Expression<double>? countedCash,
    Expression<double>? countedMomo,
    Expression<double>? countedOther,
    Expression<double>? countedTotal,
    Expression<double>? difference,
    Expression<String>? note,
    Expression<String>? status,
    Expression<String>? reconciledBy,
    Expression<DateTime>? reconciledAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (year != null) 'year': year,
      if (month != null) 'month': month,
      if (recordedTotal != null) 'recorded_total': recordedTotal,
      if (countedCash != null) 'counted_cash': countedCash,
      if (countedMomo != null) 'counted_momo': countedMomo,
      if (countedOther != null) 'counted_other': countedOther,
      if (countedTotal != null) 'counted_total': countedTotal,
      if (difference != null) 'difference': difference,
      if (note != null) 'note': note,
      if (status != null) 'status': status,
      if (reconciledBy != null) 'reconciled_by': reconciledBy,
      if (reconciledAt != null) 'reconciled_at': reconciledAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WelfareReconciliationsCompanion copyWith({
    Value<int>? year,
    Value<int>? month,
    Value<double>? recordedTotal,
    Value<double>? countedCash,
    Value<double>? countedMomo,
    Value<double>? countedOther,
    Value<double>? countedTotal,
    Value<double>? difference,
    Value<String?>? note,
    Value<String>? status,
    Value<String?>? reconciledBy,
    Value<DateTime?>? reconciledAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WelfareReconciliationsCompanion(
      year: year ?? this.year,
      month: month ?? this.month,
      recordedTotal: recordedTotal ?? this.recordedTotal,
      countedCash: countedCash ?? this.countedCash,
      countedMomo: countedMomo ?? this.countedMomo,
      countedOther: countedOther ?? this.countedOther,
      countedTotal: countedTotal ?? this.countedTotal,
      difference: difference ?? this.difference,
      note: note ?? this.note,
      status: status ?? this.status,
      reconciledBy: reconciledBy ?? this.reconciledBy,
      reconciledAt: reconciledAt ?? this.reconciledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (recordedTotal.present) {
      map['recorded_total'] = Variable<double>(recordedTotal.value);
    }
    if (countedCash.present) {
      map['counted_cash'] = Variable<double>(countedCash.value);
    }
    if (countedMomo.present) {
      map['counted_momo'] = Variable<double>(countedMomo.value);
    }
    if (countedOther.present) {
      map['counted_other'] = Variable<double>(countedOther.value);
    }
    if (countedTotal.present) {
      map['counted_total'] = Variable<double>(countedTotal.value);
    }
    if (difference.present) {
      map['difference'] = Variable<double>(difference.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reconciledBy.present) {
      map['reconciled_by'] = Variable<String>(reconciledBy.value);
    }
    if (reconciledAt.present) {
      map['reconciled_at'] = Variable<DateTime>(reconciledAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WelfareReconciliationsCompanion(')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('recordedTotal: $recordedTotal, ')
          ..write('countedCash: $countedCash, ')
          ..write('countedMomo: $countedMomo, ')
          ..write('countedOther: $countedOther, ')
          ..write('countedTotal: $countedTotal, ')
          ..write('difference: $difference, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('reconciledBy: $reconciledBy, ')
          ..write('reconciledAt: $reconciledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MembersTable members = $MembersTable(this);
  late final $WelfarePaymentsTable welfarePayments = $WelfarePaymentsTable(
    this,
  );
  late final $WelfareSettingsTable welfareSettings = $WelfareSettingsTable(
    this,
  );
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $WelfareReconciliationsTable welfareReconciliations =
      $WelfareReconciliationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    members,
    welfarePayments,
    welfareSettings,
    syncOutbox,
    welfareReconciliations,
  ];
}

typedef $$MembersTableCreateCompanionBuilder =
    MembersCompanion Function({
      required String id,
      Value<String?> memberCode,
      required String fullName,
      Value<String?> phone,
      Value<String?> groupName,
      Value<String?> email,
      Value<String?> photoPath,
      Value<String?> photoUrl,
      Value<String> status,
      Value<bool> isActive,
      Value<String?> gender,
      Value<DateTime?> dateOfBirth,
      Value<String?> residentialAddress,
      Value<String?> emergencyContactName,
      Value<String?> emergencyContactPhone,
      Value<DateTime?> membershipStartDate,
      Value<String?> occupation,
      Value<String?> maritalStatus,
      Value<String?> nextOfKinName,
      Value<String?> nextOfKinPhone,
      Value<String?> nationalId,
      Value<bool> consentGiven,
      Value<DateTime?> consentAt,
      Value<String> membershipType,
      Value<String?> treasurerNotes,
      required DateTime createdAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$MembersTableUpdateCompanionBuilder =
    MembersCompanion Function({
      Value<String> id,
      Value<String?> memberCode,
      Value<String> fullName,
      Value<String?> phone,
      Value<String?> groupName,
      Value<String?> email,
      Value<String?> photoPath,
      Value<String?> photoUrl,
      Value<String> status,
      Value<bool> isActive,
      Value<String?> gender,
      Value<DateTime?> dateOfBirth,
      Value<String?> residentialAddress,
      Value<String?> emergencyContactName,
      Value<String?> emergencyContactPhone,
      Value<DateTime?> membershipStartDate,
      Value<String?> occupation,
      Value<String?> maritalStatus,
      Value<String?> nextOfKinName,
      Value<String?> nextOfKinPhone,
      Value<String?> nationalId,
      Value<bool> consentGiven,
      Value<DateTime?> consentAt,
      Value<String> membershipType,
      Value<String?> treasurerNotes,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

class $$MembersTableFilterComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberCode => $composableBuilder(
    column: $table.memberCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get residentialAddress => $composableBuilder(
    column: $table.residentialAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emergencyContactName => $composableBuilder(
    column: $table.emergencyContactName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emergencyContactPhone => $composableBuilder(
    column: $table.emergencyContactPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get membershipStartDate => $composableBuilder(
    column: $table.membershipStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occupation => $composableBuilder(
    column: $table.occupation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get maritalStatus => $composableBuilder(
    column: $table.maritalStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextOfKinName => $composableBuilder(
    column: $table.nextOfKinName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextOfKinPhone => $composableBuilder(
    column: $table.nextOfKinPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get consentGiven => $composableBuilder(
    column: $table.consentGiven,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get consentAt => $composableBuilder(
    column: $table.consentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipType => $composableBuilder(
    column: $table.membershipType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get treasurerNotes => $composableBuilder(
    column: $table.treasurerNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MembersTableOrderingComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberCode => $composableBuilder(
    column: $table.memberCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get residentialAddress => $composableBuilder(
    column: $table.residentialAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emergencyContactName => $composableBuilder(
    column: $table.emergencyContactName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emergencyContactPhone => $composableBuilder(
    column: $table.emergencyContactPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get membershipStartDate => $composableBuilder(
    column: $table.membershipStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occupation => $composableBuilder(
    column: $table.occupation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get maritalStatus => $composableBuilder(
    column: $table.maritalStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextOfKinName => $composableBuilder(
    column: $table.nextOfKinName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextOfKinPhone => $composableBuilder(
    column: $table.nextOfKinPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get consentGiven => $composableBuilder(
    column: $table.consentGiven,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get consentAt => $composableBuilder(
    column: $table.consentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipType => $composableBuilder(
    column: $table.membershipType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get treasurerNotes => $composableBuilder(
    column: $table.treasurerNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get memberCode => $composableBuilder(
    column: $table.memberCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get groupName =>
      $composableBuilder(column: $table.groupName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get residentialAddress => $composableBuilder(
    column: $table.residentialAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emergencyContactName => $composableBuilder(
    column: $table.emergencyContactName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emergencyContactPhone => $composableBuilder(
    column: $table.emergencyContactPhone,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get membershipStartDate => $composableBuilder(
    column: $table.membershipStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occupation => $composableBuilder(
    column: $table.occupation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get maritalStatus => $composableBuilder(
    column: $table.maritalStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextOfKinName => $composableBuilder(
    column: $table.nextOfKinName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextOfKinPhone => $composableBuilder(
    column: $table.nextOfKinPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get consentGiven => $composableBuilder(
    column: $table.consentGiven,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get consentAt =>
      $composableBuilder(column: $table.consentAt, builder: (column) => column);

  GeneratedColumn<String> get membershipType => $composableBuilder(
    column: $table.membershipType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get treasurerNotes => $composableBuilder(
    column: $table.treasurerNotes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MembersTable,
          Member,
          $$MembersTableFilterComposer,
          $$MembersTableOrderingComposer,
          $$MembersTableAnnotationComposer,
          $$MembersTableCreateCompanionBuilder,
          $$MembersTableUpdateCompanionBuilder,
          (Member, BaseReferences<_$AppDatabase, $MembersTable, Member>),
          Member,
          PrefetchHooks Function()
        > {
  $$MembersTableTableManager(_$AppDatabase db, $MembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> memberCode = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> groupName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<DateTime?> dateOfBirth = const Value.absent(),
                Value<String?> residentialAddress = const Value.absent(),
                Value<String?> emergencyContactName = const Value.absent(),
                Value<String?> emergencyContactPhone = const Value.absent(),
                Value<DateTime?> membershipStartDate = const Value.absent(),
                Value<String?> occupation = const Value.absent(),
                Value<String?> maritalStatus = const Value.absent(),
                Value<String?> nextOfKinName = const Value.absent(),
                Value<String?> nextOfKinPhone = const Value.absent(),
                Value<String?> nationalId = const Value.absent(),
                Value<bool> consentGiven = const Value.absent(),
                Value<DateTime?> consentAt = const Value.absent(),
                Value<String> membershipType = const Value.absent(),
                Value<String?> treasurerNotes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion(
                id: id,
                memberCode: memberCode,
                fullName: fullName,
                phone: phone,
                groupName: groupName,
                email: email,
                photoPath: photoPath,
                photoUrl: photoUrl,
                status: status,
                isActive: isActive,
                gender: gender,
                dateOfBirth: dateOfBirth,
                residentialAddress: residentialAddress,
                emergencyContactName: emergencyContactName,
                emergencyContactPhone: emergencyContactPhone,
                membershipStartDate: membershipStartDate,
                occupation: occupation,
                maritalStatus: maritalStatus,
                nextOfKinName: nextOfKinName,
                nextOfKinPhone: nextOfKinPhone,
                nationalId: nationalId,
                consentGiven: consentGiven,
                consentAt: consentAt,
                membershipType: membershipType,
                treasurerNotes: treasurerNotes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> memberCode = const Value.absent(),
                required String fullName,
                Value<String?> phone = const Value.absent(),
                Value<String?> groupName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<DateTime?> dateOfBirth = const Value.absent(),
                Value<String?> residentialAddress = const Value.absent(),
                Value<String?> emergencyContactName = const Value.absent(),
                Value<String?> emergencyContactPhone = const Value.absent(),
                Value<DateTime?> membershipStartDate = const Value.absent(),
                Value<String?> occupation = const Value.absent(),
                Value<String?> maritalStatus = const Value.absent(),
                Value<String?> nextOfKinName = const Value.absent(),
                Value<String?> nextOfKinPhone = const Value.absent(),
                Value<String?> nationalId = const Value.absent(),
                Value<bool> consentGiven = const Value.absent(),
                Value<DateTime?> consentAt = const Value.absent(),
                Value<String> membershipType = const Value.absent(),
                Value<String?> treasurerNotes = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion.insert(
                id: id,
                memberCode: memberCode,
                fullName: fullName,
                phone: phone,
                groupName: groupName,
                email: email,
                photoPath: photoPath,
                photoUrl: photoUrl,
                status: status,
                isActive: isActive,
                gender: gender,
                dateOfBirth: dateOfBirth,
                residentialAddress: residentialAddress,
                emergencyContactName: emergencyContactName,
                emergencyContactPhone: emergencyContactPhone,
                membershipStartDate: membershipStartDate,
                occupation: occupation,
                maritalStatus: maritalStatus,
                nextOfKinName: nextOfKinName,
                nextOfKinPhone: nextOfKinPhone,
                nationalId: nationalId,
                consentGiven: consentGiven,
                consentAt: consentAt,
                membershipType: membershipType,
                treasurerNotes: treasurerNotes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MembersTable, Member>(table),
                  BaseReferences<_$AppDatabase, $MembersTable, Member>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MembersTable,
      Member,
      $$MembersTableFilterComposer,
      $$MembersTableOrderingComposer,
      $$MembersTableAnnotationComposer,
      $$MembersTableCreateCompanionBuilder,
      $$MembersTableUpdateCompanionBuilder,
      (Member, BaseReferences<_$AppDatabase, $MembersTable, Member>),
      Member,
      PrefetchHooks Function()
    >;
typedef $$WelfarePaymentsTableCreateCompanionBuilder =
    WelfarePaymentsCompanion Function({
      required String id,
      required String memberId,
      required int welfareYear,
      Value<int> month,
      Value<double> amount,
      Value<String> status,
      Value<String?> recordedBy,
      Value<String?> voidReason,
      Value<String?> note,
      Value<String?> idempotencyKey,
      required DateTime paidAt,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<bool> synced,
      Value<int> rowid,
    });
typedef $$WelfarePaymentsTableUpdateCompanionBuilder =
    WelfarePaymentsCompanion Function({
      Value<String> id,
      Value<String> memberId,
      Value<int> welfareYear,
      Value<int> month,
      Value<double> amount,
      Value<String> status,
      Value<String?> recordedBy,
      Value<String?> voidReason,
      Value<String?> note,
      Value<String?> idempotencyKey,
      Value<DateTime> paidAt,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<bool> synced,
      Value<int> rowid,
    });

class $$WelfarePaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $WelfarePaymentsTable> {
  $$WelfarePaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get welfareYear => $composableBuilder(
    column: $table.welfareYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WelfarePaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $WelfarePaymentsTable> {
  $$WelfarePaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get welfareYear => $composableBuilder(
    column: $table.welfareYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WelfarePaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WelfarePaymentsTable> {
  $$WelfarePaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get welfareYear => $composableBuilder(
    column: $table.welfareYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$WelfarePaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WelfarePaymentsTable,
          WelfarePayment,
          $$WelfarePaymentsTableFilterComposer,
          $$WelfarePaymentsTableOrderingComposer,
          $$WelfarePaymentsTableAnnotationComposer,
          $$WelfarePaymentsTableCreateCompanionBuilder,
          $$WelfarePaymentsTableUpdateCompanionBuilder,
          (
            WelfarePayment,
            BaseReferences<
              _$AppDatabase,
              $WelfarePaymentsTable,
              WelfarePayment
            >,
          ),
          WelfarePayment,
          PrefetchHooks Function()
        > {
  $$WelfarePaymentsTableTableManager(
    _$AppDatabase db,
    $WelfarePaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WelfarePaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WelfarePaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WelfarePaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<int> welfareYear = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> recordedBy = const Value.absent(),
                Value<String?> voidReason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> idempotencyKey = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WelfarePaymentsCompanion(
                id: id,
                memberId: memberId,
                welfareYear: welfareYear,
                month: month,
                amount: amount,
                status: status,
                recordedBy: recordedBy,
                voidReason: voidReason,
                note: note,
                idempotencyKey: idempotencyKey,
                paidAt: paidAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                synced: synced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String memberId,
                required int welfareYear,
                Value<int> month = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> recordedBy = const Value.absent(),
                Value<String?> voidReason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> idempotencyKey = const Value.absent(),
                required DateTime paidAt,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WelfarePaymentsCompanion.insert(
                id: id,
                memberId: memberId,
                welfareYear: welfareYear,
                month: month,
                amount: amount,
                status: status,
                recordedBy: recordedBy,
                voidReason: voidReason,
                note: note,
                idempotencyKey: idempotencyKey,
                paidAt: paidAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                synced: synced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WelfarePaymentsTable, WelfarePayment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WelfarePaymentsTable,
                    WelfarePayment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WelfarePaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WelfarePaymentsTable,
      WelfarePayment,
      $$WelfarePaymentsTableFilterComposer,
      $$WelfarePaymentsTableOrderingComposer,
      $$WelfarePaymentsTableAnnotationComposer,
      $$WelfarePaymentsTableCreateCompanionBuilder,
      $$WelfarePaymentsTableUpdateCompanionBuilder,
      (
        WelfarePayment,
        BaseReferences<_$AppDatabase, $WelfarePaymentsTable, WelfarePayment>,
      ),
      WelfarePayment,
      PrefetchHooks Function()
    >;
typedef $$WelfareSettingsTableCreateCompanionBuilder =
    WelfareSettingsCompanion Function({
      Value<int> year,
      required double monthlyAmount,
      required double annualTarget,
      Value<bool> carryOverUnpaid,
      Value<bool> registrationLinkActive,
      required DateTime configuredAt,
    });
typedef $$WelfareSettingsTableUpdateCompanionBuilder =
    WelfareSettingsCompanion Function({
      Value<int> year,
      Value<double> monthlyAmount,
      Value<double> annualTarget,
      Value<bool> carryOverUnpaid,
      Value<bool> registrationLinkActive,
      Value<DateTime> configuredAt,
    });

class $$WelfareSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $WelfareSettingsTable> {
  $$WelfareSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monthlyAmount => $composableBuilder(
    column: $table.monthlyAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get annualTarget => $composableBuilder(
    column: $table.annualTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get carryOverUnpaid => $composableBuilder(
    column: $table.carryOverUnpaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get registrationLinkActive => $composableBuilder(
    column: $table.registrationLinkActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get configuredAt => $composableBuilder(
    column: $table.configuredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WelfareSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $WelfareSettingsTable> {
  $$WelfareSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monthlyAmount => $composableBuilder(
    column: $table.monthlyAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get annualTarget => $composableBuilder(
    column: $table.annualTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get carryOverUnpaid => $composableBuilder(
    column: $table.carryOverUnpaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get registrationLinkActive => $composableBuilder(
    column: $table.registrationLinkActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get configuredAt => $composableBuilder(
    column: $table.configuredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WelfareSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WelfareSettingsTable> {
  $$WelfareSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<double> get monthlyAmount => $composableBuilder(
    column: $table.monthlyAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get annualTarget => $composableBuilder(
    column: $table.annualTarget,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get carryOverUnpaid => $composableBuilder(
    column: $table.carryOverUnpaid,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get registrationLinkActive => $composableBuilder(
    column: $table.registrationLinkActive,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get configuredAt => $composableBuilder(
    column: $table.configuredAt,
    builder: (column) => column,
  );
}

class $$WelfareSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WelfareSettingsTable,
          WelfareSetting,
          $$WelfareSettingsTableFilterComposer,
          $$WelfareSettingsTableOrderingComposer,
          $$WelfareSettingsTableAnnotationComposer,
          $$WelfareSettingsTableCreateCompanionBuilder,
          $$WelfareSettingsTableUpdateCompanionBuilder,
          (
            WelfareSetting,
            BaseReferences<
              _$AppDatabase,
              $WelfareSettingsTable,
              WelfareSetting
            >,
          ),
          WelfareSetting,
          PrefetchHooks Function()
        > {
  $$WelfareSettingsTableTableManager(
    _$AppDatabase db,
    $WelfareSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WelfareSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WelfareSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WelfareSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> year = const Value.absent(),
                Value<double> monthlyAmount = const Value.absent(),
                Value<double> annualTarget = const Value.absent(),
                Value<bool> carryOverUnpaid = const Value.absent(),
                Value<bool> registrationLinkActive = const Value.absent(),
                Value<DateTime> configuredAt = const Value.absent(),
              }) => WelfareSettingsCompanion(
                year: year,
                monthlyAmount: monthlyAmount,
                annualTarget: annualTarget,
                carryOverUnpaid: carryOverUnpaid,
                registrationLinkActive: registrationLinkActive,
                configuredAt: configuredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> year = const Value.absent(),
                required double monthlyAmount,
                required double annualTarget,
                Value<bool> carryOverUnpaid = const Value.absent(),
                Value<bool> registrationLinkActive = const Value.absent(),
                required DateTime configuredAt,
              }) => WelfareSettingsCompanion.insert(
                year: year,
                monthlyAmount: monthlyAmount,
                annualTarget: annualTarget,
                carryOverUnpaid: carryOverUnpaid,
                registrationLinkActive: registrationLinkActive,
                configuredAt: configuredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WelfareSettingsTable, WelfareSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WelfareSettingsTable,
                    WelfareSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WelfareSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WelfareSettingsTable,
      WelfareSetting,
      $$WelfareSettingsTableFilterComposer,
      $$WelfareSettingsTableOrderingComposer,
      $$WelfareSettingsTableAnnotationComposer,
      $$WelfareSettingsTableCreateCompanionBuilder,
      $$WelfareSettingsTableUpdateCompanionBuilder,
      (
        WelfareSetting,
        BaseReferences<_$AppDatabase, $WelfareSettingsTable, WelfareSetting>,
      ),
      WelfareSetting,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String operation,
      required String payload,
      required DateTime createdAt,
      Value<bool> synced,
      Value<int> rowid,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> operation,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<bool> synced,
      Value<int> rowid,
    });

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxItem,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxItem,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxItem>,
          ),
          SyncOutboxItem,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payload: payload,
                createdAt: createdAt,
                synced: synced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String operation,
                required String payload,
                required DateTime createdAt,
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payload: payload,
                createdAt: createdAt,
                synced: synced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, SyncOutboxItem>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTable,
                    SyncOutboxItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxItem,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxItem,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxItem>,
      ),
      SyncOutboxItem,
      PrefetchHooks Function()
    >;
typedef $$WelfareReconciliationsTableCreateCompanionBuilder =
    WelfareReconciliationsCompanion Function({
      required int year,
      required int month,
      Value<double> recordedTotal,
      Value<double> countedCash,
      Value<double> countedMomo,
      Value<double> countedOther,
      Value<double> countedTotal,
      Value<double> difference,
      Value<String?> note,
      Value<String> status,
      Value<String?> reconciledBy,
      Value<DateTime?> reconciledAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WelfareReconciliationsTableUpdateCompanionBuilder =
    WelfareReconciliationsCompanion Function({
      Value<int> year,
      Value<int> month,
      Value<double> recordedTotal,
      Value<double> countedCash,
      Value<double> countedMomo,
      Value<double> countedOther,
      Value<double> countedTotal,
      Value<double> difference,
      Value<String?> note,
      Value<String> status,
      Value<String?> reconciledBy,
      Value<DateTime?> reconciledAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WelfareReconciliationsTableFilterComposer
    extends Composer<_$AppDatabase, $WelfareReconciliationsTable> {
  $$WelfareReconciliationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get recordedTotal => $composableBuilder(
    column: $table.recordedTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get countedMomo => $composableBuilder(
    column: $table.countedMomo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get countedOther => $composableBuilder(
    column: $table.countedOther,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get countedTotal => $composableBuilder(
    column: $table.countedTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reconciledBy => $composableBuilder(
    column: $table.reconciledBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reconciledAt => $composableBuilder(
    column: $table.reconciledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WelfareReconciliationsTableOrderingComposer
    extends Composer<_$AppDatabase, $WelfareReconciliationsTable> {
  $$WelfareReconciliationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get recordedTotal => $composableBuilder(
    column: $table.recordedTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get countedMomo => $composableBuilder(
    column: $table.countedMomo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get countedOther => $composableBuilder(
    column: $table.countedOther,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get countedTotal => $composableBuilder(
    column: $table.countedTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reconciledBy => $composableBuilder(
    column: $table.reconciledBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reconciledAt => $composableBuilder(
    column: $table.reconciledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WelfareReconciliationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WelfareReconciliationsTable> {
  $$WelfareReconciliationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<double> get recordedTotal => $composableBuilder(
    column: $table.recordedTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => column,
  );

  GeneratedColumn<double> get countedMomo => $composableBuilder(
    column: $table.countedMomo,
    builder: (column) => column,
  );

  GeneratedColumn<double> get countedOther => $composableBuilder(
    column: $table.countedOther,
    builder: (column) => column,
  );

  GeneratedColumn<double> get countedTotal => $composableBuilder(
    column: $table.countedTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get reconciledBy => $composableBuilder(
    column: $table.reconciledBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reconciledAt => $composableBuilder(
    column: $table.reconciledAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WelfareReconciliationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WelfareReconciliationsTable,
          WelfareReconciliation,
          $$WelfareReconciliationsTableFilterComposer,
          $$WelfareReconciliationsTableOrderingComposer,
          $$WelfareReconciliationsTableAnnotationComposer,
          $$WelfareReconciliationsTableCreateCompanionBuilder,
          $$WelfareReconciliationsTableUpdateCompanionBuilder,
          (
            WelfareReconciliation,
            BaseReferences<
              _$AppDatabase,
              $WelfareReconciliationsTable,
              WelfareReconciliation
            >,
          ),
          WelfareReconciliation,
          PrefetchHooks Function()
        > {
  $$WelfareReconciliationsTableTableManager(
    _$AppDatabase db,
    $WelfareReconciliationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WelfareReconciliationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WelfareReconciliationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WelfareReconciliationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> year = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<double> recordedTotal = const Value.absent(),
                Value<double> countedCash = const Value.absent(),
                Value<double> countedMomo = const Value.absent(),
                Value<double> countedOther = const Value.absent(),
                Value<double> countedTotal = const Value.absent(),
                Value<double> difference = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> reconciledBy = const Value.absent(),
                Value<DateTime?> reconciledAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WelfareReconciliationsCompanion(
                year: year,
                month: month,
                recordedTotal: recordedTotal,
                countedCash: countedCash,
                countedMomo: countedMomo,
                countedOther: countedOther,
                countedTotal: countedTotal,
                difference: difference,
                note: note,
                status: status,
                reconciledBy: reconciledBy,
                reconciledAt: reconciledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int year,
                required int month,
                Value<double> recordedTotal = const Value.absent(),
                Value<double> countedCash = const Value.absent(),
                Value<double> countedMomo = const Value.absent(),
                Value<double> countedOther = const Value.absent(),
                Value<double> countedTotal = const Value.absent(),
                Value<double> difference = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> reconciledBy = const Value.absent(),
                Value<DateTime?> reconciledAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WelfareReconciliationsCompanion.insert(
                year: year,
                month: month,
                recordedTotal: recordedTotal,
                countedCash: countedCash,
                countedMomo: countedMomo,
                countedOther: countedOther,
                countedTotal: countedTotal,
                difference: difference,
                note: note,
                status: status,
                reconciledBy: reconciledBy,
                reconciledAt: reconciledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $WelfareReconciliationsTable,
                    WelfareReconciliation
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WelfareReconciliationsTable,
                    WelfareReconciliation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WelfareReconciliationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WelfareReconciliationsTable,
      WelfareReconciliation,
      $$WelfareReconciliationsTableFilterComposer,
      $$WelfareReconciliationsTableOrderingComposer,
      $$WelfareReconciliationsTableAnnotationComposer,
      $$WelfareReconciliationsTableCreateCompanionBuilder,
      $$WelfareReconciliationsTableUpdateCompanionBuilder,
      (
        WelfareReconciliation,
        BaseReferences<
          _$AppDatabase,
          $WelfareReconciliationsTable,
          WelfareReconciliation
        >,
      ),
      WelfareReconciliation,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db, _db.members);
  $$WelfarePaymentsTableTableManager get welfarePayments =>
      $$WelfarePaymentsTableTableManager(_db, _db.welfarePayments);
  $$WelfareSettingsTableTableManager get welfareSettings =>
      $$WelfareSettingsTableTableManager(_db, _db.welfareSettings);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$WelfareReconciliationsTableTableManager get welfareReconciliations =>
      $$WelfareReconciliationsTableTableManager(
        _db,
        _db.welfareReconciliations,
      );
}
