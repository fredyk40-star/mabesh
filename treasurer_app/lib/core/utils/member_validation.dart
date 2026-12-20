import '../models/member_details.dart';

/// Member profile field options and validation shared by the app forms.
/// Keep options in sync with `web_portal/src/lib/memberValidation.ts`.
const List<String> kGenderOptions = ['Male', 'Female', 'Prefer not to say'];

const List<String> kMaritalStatusOptions = [
  'Single',
  'Married',
  'Widowed',
  'Divorced',
  'Prefer not to say',
];

const List<String> kMembershipTypes = ['member', 'associate'];

String membershipTypeLabel(String value) =>
    value == 'associate' ? 'Associate' : 'Member';

String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

/// Canonical local Ghana phone format (`0XXXXXXXXX`). Accepts +233 / 233
/// international forms and 9-digit numbers typed without the leading 0.
String normalizeGhanaPhone(String? input) {
  final raw = (input ?? '').trim();
  if (raw.isEmpty) return '';
  final digits = digitsOnly(raw);
  if (digits.startsWith('233') && digits.length == 12) {
    return '0${digits.substring(3)}';
  }
  if (digits.length == 9) return '0$digits';
  return digits;
}

bool isValidGhanaPhone(String? input) {
  final digits = normalizeGhanaPhone(input);
  return RegExp(r'^0\d{9}$').hasMatch(digits);
}

String? validateGhanaPhone(String? input, {bool required = false}) {
  final raw = (input ?? '').trim();
  if (raw.isEmpty) {
    return required ? 'Enter a phone number.' : null;
  }
  if (!isValidGhanaPhone(raw)) {
    return 'Enter a valid Ghana phone number, e.g. 024 123 4567.';
  }
  return null;
}

bool isValidEmail(String? input) {
  final value = (input ?? '').trim();
  if (value.isEmpty) return false;
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
}

String? validateEmailField(String? input) {
  final value = (input ?? '').trim();
  if (value.isEmpty) return null;
  if (!isValidEmail(value)) return 'Enter a valid email address.';
  return null;
}

String formatMemberDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/'
    '${date.year}';

/// Whole years since [date] as of today (or [now]), never negative.
int ageFromDate(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  var age = today.year - date.year;
  if (today.month < date.month ||
      (today.month == date.month && today.day < date.day)) {
    age--;
  }
  return age < 0 ? 0 : age;
}

String dateOnlyIso(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Returns the first validation problem in [details], or null when valid.
/// Empty optional fields are accepted unless marked required.
String? validateMemberDetails(
  MemberDetails details, {
  bool requireConsent = false,
  bool requireGender = false,
  bool requireResidentialAddress = false,
  bool requireMembershipType = false,
}) {
  final emailError = validateEmailField(details.email);
  if (emailError != null) return emailError;

  final gender = details.gender;
  if (requireGender && (gender == null || gender.isEmpty)) {
    return 'Select a gender.';
  }
  if (gender != null && !kGenderOptions.contains(gender)) {
    return 'Choose a valid gender option.';
  }

  final now = DateTime.now();
  final dob = details.dateOfBirth;
  if (dob != null) {
    final today = DateTime(now.year, now.month, now.day);
    if (dob.isAfter(today)) return 'Date of birth cannot be in the future.';
    if (dob.year < 1900) return 'Enter a valid date of birth.';
  }

  final address = (details.residentialAddress ?? '').trim();
  if (requireResidentialAddress && address.isEmpty) {
    return 'Enter residential address or town.';
  }

  final emergencyPhoneError = validateGhanaPhone(details.emergencyContactPhone);
  if (emergencyPhoneError != null) return emergencyPhoneError;

  if (details.membershipStartDate != null) {
    final today = DateTime(now.year, now.month, now.day);
    if (details.membershipStartDate!.isAfter(today)) {
      return 'Membership start date cannot be in the future.';
    }
  }

  final marital = details.maritalStatus;
  if (marital != null && !kMaritalStatusOptions.contains(marital)) {
    return 'Choose a valid marital status.';
  }

  final nextKinPhoneError = validateGhanaPhone(details.nextOfKinPhone);
  if (nextKinPhoneError != null) return nextKinPhoneError;

  if (requireMembershipType && details.membershipType.trim().isEmpty) {
    return 'Select a membership type.';
  }
  if (!kMembershipTypes.contains(details.membershipType)) {
    return 'Choose a valid membership type.';
  }

  if (requireConsent && !details.consentGiven) {
    return 'Please confirm consent to store the member’s records.';
  }
  return null;
}
