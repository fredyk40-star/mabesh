/// Member profile options and validation shared by the web forms.
/// Keep in sync with `treasurer_app/lib/core/utils/member_validation.dart`.
export const GENDER_OPTIONS = [
  "Male",
  "Female",
  "Prefer not to say",
] as const;

export const MARITAL_STATUS_OPTIONS = [
  "Single",
  "Married",
  "Widowed",
  "Divorced",
  "Prefer not to say",
] as const;

export const MEMBERSHIP_TYPES = [
  { value: "member", label: "Member" },
  { value: "associate", label: "Associate" },
] as const;

export function normalizeGhanaPhone(input?: string | null): string {
  const raw = (input ?? "").trim();
  if (!raw) return "";
  const digits = raw.replace(/\D/g, "");
  if (digits.startsWith("233") && digits.length === 12) {
    return `0${digits.slice(3)}`;
  }
  if (digits.length === 9) return `0${digits}`;
  return digits;
}

export function isValidGhanaPhone(input?: string | null): boolean {
  return /^0\d{9}$/.test(normalizeGhanaPhone(input));
}

export function validateGhanaPhone(
  input: string | null | undefined,
  required = false,
): string | null {
  const raw = (input ?? "").trim();
  if (!raw) return required ? "Enter a phone number." : null;
  if (!isValidGhanaPhone(raw)) {
    return "Enter a valid Ghana phone number, e.g. 024 123 4567.";
  }
  return null;
}

export function validateEmailField(
  input: string | null | undefined,
): string | null {
  const value = (input ?? "").trim();
  if (!value) return null;
  return /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(value)
    ? null
    : "Enter a valid email address.";
}

export function todayIso(): string {
  const now = new Date();
  const month = `${now.getMonth() + 1}`.padStart(2, "0");
  const day = `${now.getDate()}`.padStart(2, "0");
  return `${now.getFullYear()}-${month}-${day}`;
}
