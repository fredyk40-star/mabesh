"use client";

import { useState } from "react";

import { MEMBER_GROUPS, OTHER_GROUP } from "@/lib/memberGroups";
import {
  GENDER_OPTIONS,
  MARITAL_STATUS_OPTIONS,
  MEMBERSHIP_TYPES,
  normalizeGhanaPhone,
  todayIso,
  validateEmailField,
  validateGhanaPhone,
} from "@/lib/memberValidation";
import { createClient } from "@/lib/supabase/client";

/// Reduces a phone photo to a ~400px JPEG (typically 30–50 KB) in the
/// browser — no extra image package needed on the web portal.
async function compressAvatar(file: File): Promise<Blob> {
  const bitmap = await createImageBitmap(file);
  const maxSide = 400;
  const scale = Math.min(1, maxSide / Math.max(bitmap.width, bitmap.height));
  const canvas = document.createElement("canvas");
  canvas.width = Math.max(1, Math.round(bitmap.width * scale));
  canvas.height = Math.max(1, Math.round(bitmap.height * scale));
  const context = canvas.getContext("2d");
  if (!context) throw new Error("Canvas is unavailable");
  context.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
  bitmap.close();

  const blob = await new Promise<Blob | null>((resolve) =>
    canvas.toBlob(resolve, "image/jpeg", 0.7),
  );
  if (!blob) throw new Error("Could not compress the photo");
  return blob;
}

export function RegistrationForm({
  mode,
  extendedReady = true,
}: {
  mode: "public" | "volunteer";
  extendedReady?: boolean;
}) {
  const [supabase] = useState(() => createClient());
  const [fullName, setFullName] = useState("");
  const [phone, setPhone] = useState("");
  const [groupChoice, setGroupChoice] = useState("");
  const [customGroup, setCustomGroup] = useState("");
  const [email, setEmail] = useState("");
  const [gender, setGender] = useState("");
  const [dateOfBirth, setDateOfBirth] = useState("");
  const [residentialAddress, setResidentialAddress] = useState("");
  const [emergencyContactName, setEmergencyContactName] = useState("");
  const [emergencyContactPhone, setEmergencyContactPhone] = useState("");
  const [membershipStartDate, setMembershipStartDate] = useState("");
  const [occupation, setOccupation] = useState("");
  const [maritalStatus, setMaritalStatus] = useState("");
  const [nextOfKinName, setNextOfKinName] = useState("");
  const [nextOfKinPhone, setNextOfKinPhone] = useState("");
  const [nationalId, setNationalId] = useState("");
  const [consentGiven, setConsentGiven] = useState(false);
  const [membershipType, setMembershipType] = useState("member");
  const [avatar, setAvatar] = useState<File | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [duplicateWarning, setDuplicateWarning] = useState<string[]>([]);
  const [code, setCode] = useState("");
  const [copied, setCopied] = useState(false);
  const [detailsOpen, setDetailsOpen] = useState(true);

  const maxDate = todayIso();

  async function duplicateWarnings(
    name: string,
    normalizedPhone: string,
    includeName: boolean,
  ): Promise<string[]> {
    const warnings: string[] = [];
    if (!name && !normalizedPhone) return warnings;

    if (includeName) {
      // Advisory duplicate check. A missing function (older database) falls
      // back to the phone-only helper, then to no warning.
      const { data, error: checkError } = await supabase.rpc(
        "gmpc_member_duplicates",
        {
          p_full_name: name,
          p_phone: normalizedPhone || null,
        },
      );
      if (!checkError && data && typeof data === "object") {
        const result = data as { phone_taken?: boolean; name_taken?: boolean };
        if (result.phone_taken) {
          warnings.push("This phone number is already registered.");
        }
        if (result.name_taken) {
          warnings.push("A member with this name is already registered.");
        }
        return warnings;
      }
    }
    if (normalizedPhone) {
      const { data: taken, error: takenError } = await supabase.rpc(
        "gmpc_phone_taken",
        { p_phone: normalizedPhone },
      );
      if (!takenError && taken === true) {
        warnings.push("This phone number is already registered.");
      }
    }
    return warnings;
  }

  async function submit(event?: React.FormEvent, force = false) {
    event?.preventDefault();
    setError("");
    setDuplicateWarning([]);
    setCode("");
    setCopied(false);

    const trimmedName = fullName.trim();
    if (!trimmedName) {
      setError("Enter the member’s full name.");
      return;
    }
    const phoneError = validateGhanaPhone(phone);
    if (phoneError) {
      setError(phoneError);
      return;
    }
    if (!phone.trim()) {
      setError("Enter a phone number.");
      return;
    }
    const normalizedPhone = normalizeGhanaPhone(phone);

    const chosenGroup =
      groupChoice === OTHER_GROUP ? customGroup.trim() : groupChoice;
    if (!groupChoice) {
      setError("Select a group name.");
      return;
    }
    if (groupChoice === OTHER_GROUP && !chosenGroup) {
      setError("Enter the group name or choose a group.");
      return;
    }

    if (!gender) {
      setDetailsOpen(true);
      setError("Select a gender.");
      return;
    }
    if (!residentialAddress.trim()) {
      setDetailsOpen(true);
      setError("Enter residential address or town.");
      return;
    }
    if (!membershipType) {
      setDetailsOpen(true);
      setError("Select a membership type.");
      return;
    }
    const emailError = validateEmailField(email);
    if (emailError) {
      setError(emailError);
      return;
    }
    if (dateOfBirth && dateOfBirth > maxDate) {
      setError("Date of birth cannot be in the future.");
      return;
    }
    const emergencyPhoneError = validateGhanaPhone(emergencyContactPhone);
    if (emergencyPhoneError) {
      setError(emergencyPhoneError);
      return;
    }
    if (membershipStartDate && membershipStartDate > maxDate) {
      setError("Membership start date cannot be in the future.");
      return;
    }
    const nextKinPhoneError = validateGhanaPhone(nextOfKinPhone);
    if (nextKinPhoneError) {
      setError(nextKinPhoneError);
      return;
    }

    const normalizedEmergencyPhone = emergencyContactPhone.trim()
      ? normalizeGhanaPhone(emergencyContactPhone)
      : null;
    const normalizedNextKinPhone = nextOfKinPhone.trim()
      ? normalizeGhanaPhone(nextOfKinPhone)
      : null;

    setBusy(true);
    try {
      if (!force) {
        const warnings = await duplicateWarnings(
          trimmedName,
          normalizedPhone ?? "",
          extendedReady,
        );
        if (warnings.length > 0) {
          setDuplicateWarning(warnings);
          return;
        }
      }

      let photoUrl: string | null = null;
      if (mode === "public" && avatar) {
        const blob = await compressAvatar(avatar);
        const path = `${crypto.randomUUID()}.jpg`;
        const { error: uploadError } = await supabase.storage
          .from("member-photos")
          .upload(path, blob, {
            contentType: "image/jpeg",
          });
        if (uploadError) throw uploadError;
        photoUrl = path;
      }

      const basicArgs = {
        p_full_name: trimmedName,
        p_phone: normalizedPhone,
        p_group_name: chosenGroup || null,
      };
      const sharedArgs = extendedReady
        ? {
            ...basicArgs,
            p_email: email.trim() || null,
            p_gender: gender || null,
            p_date_of_birth: dateOfBirth || null,
            p_residential_address: residentialAddress.trim() || null,
            p_emergency_contact_name: emergencyContactName.trim() || null,
            p_emergency_contact_phone: normalizedEmergencyPhone,
            p_membership_start_date: membershipStartDate || null,
            p_occupation: occupation.trim() || null,
            p_marital_status: maritalStatus || null,
            p_next_of_kin_name: nextOfKinName.trim() || null,
            p_next_of_kin_phone: normalizedNextKinPhone,
            p_national_id: nationalId.trim() || null,
            p_consent_given: consentGiven,
            p_membership_type: membershipType,
          }
        : basicArgs;
      const rpcName =
        mode === "public"
          ? "gmpc_register_member"
          : "gmpc_staff_register_member";
      const args =
        mode === "public"
          ? { ...sharedArgs, p_photo_url: photoUrl }
          : sharedArgs;

      const { data, error: rpcError } = await supabase.rpc(rpcName, args);
      if (rpcError) {
        if (rpcError.code === "PGRST202") {
          throw new Error(
            "Registration service is being updated. Please try again shortly.",
          );
        }
        throw rpcError;
      }

      const rows = Array.isArray(data) ? data : [data];
      const memberCode = (rows[0] as { member_code?: string } | null)
        ?.member_code;
      setCode(memberCode ?? "Saved");
      setFullName("");
      setPhone("");
      setGroupChoice("");
      setCustomGroup("");
      setEmail("");
      setGender("");
      setDateOfBirth("");
      setResidentialAddress("");
      setEmergencyContactName("");
      setEmergencyContactPhone("");
      setMembershipStartDate("");
      setOccupation("");
      setMaritalStatus("");
      setNextOfKinName("");
      setNextOfKinPhone("");
      setNationalId("");
      setConsentGiven(false);
      setMembershipType("member");
      setAvatar(null);
    } catch (caught) {
      setError(
        caught instanceof Error &&
          caught.message.startsWith("Registration service")
          ? caught.message
          : "Could not save the member. Please try again.",
      );
    } finally {
      setBusy(false);
    }
  }

  return (
    <form onSubmit={submit} className="gmpc-card w-full">
      <h1 className="text-2xl font-bold">
        {mode === "public" ? "Register as a Member" : "Register a Member"}
      </h1>
      <p className="gmpc-muted mt-2 text-base">
        {mode === "public"
          ? "Add your details to the GMPC welfare scheme."
          : "Fast registration from the volunteer desk."}
      </p>

      {code && (
        <div className="gmpc-card mt-5 border-gmpc-accent bg-white">
          <p className="text-lg font-semibold">
            {mode === "public"
              ? "Registration received"
              : "Member registered"}
          </p>
          <p className="mt-1 inline-block rounded-full bg-amber-100 px-3 py-1 text-sm font-semibold text-amber-800">
            Status: Pending approval
          </p>
          <div className="mt-2 flex flex-wrap items-center gap-3">
            <p className="text-2xl font-bold text-gmpc-primary">
              {code.startsWith("GMPC-") ? code : `GMPC ${code}`}
            </p>
            {code.startsWith("GMPC-") && (
              <button
                type="button"
                className="gmpc-button gmpc-button-outline"
                onClick={async () => {
                  await navigator.clipboard.writeText(code);
                  setCopied(true);
                }}
              >
                {copied ? "Copied" : "Copy code"}
              </button>
            )}
          </div>
          <p className="gmpc-muted mt-2 text-base">
            Keep this code. The treasurer will review and approve the
            registration; payments will be recorded against it.
          </p>
        </div>
      )}

      <div className="mt-6">
        <label className="gmpc-label" htmlFor="fullName">
          Full name *
        </label>
        <input
          id="fullName"
          className="gmpc-input"
          required
          value={fullName}
          onChange={(event) => setFullName(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="phone">
          Phone number *
        </label>
        <input
          id="phone"
          className="gmpc-input"
          type="tel"
          inputMode="tel"
          required
          placeholder="024 123 4567"
          value={phone}
          onChange={(event) => setPhone(event.target.value)}
        />
        <p className="gmpc-muted mt-2 text-sm">
          Use a Ghana number like 024 123 4567 or +233 24 123 4567.
        </p>
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="groupName">
          Group name *
        </label>
        <select
          id="groupName"
          className="gmpc-input"
          required
          value={groupChoice}
          onChange={(event) => setGroupChoice(event.target.value)}
        >
          <option value="">Select group</option>
          {MEMBER_GROUPS.map((group) => (
            <option key={group} value={group}>
              {group}
            </option>
          ))}
          <option value={OTHER_GROUP}>{OTHER_GROUP}</option>
        </select>
        {groupChoice === OTHER_GROUP && (
          <input
            className="gmpc-input mt-3"
            aria-label="Enter group name"
            placeholder="Enter group name"
            value={customGroup}
            onChange={(event) => setCustomGroup(event.target.value)}
          />
        )}
      </div>

      {extendedReady && (
        <details
          className="mt-4 rounded-xl border border-gmpc-border bg-white p-4 open:shadow-sm"
          open={detailsOpen}
          onToggle={(event) =>
            setDetailsOpen((event.target as HTMLDetailsElement).open)
          }
        >
          <summary className="cursor-pointer select-none text-lg font-semibold text-gmpc-primary">
            More details
          </summary>
          <p className="gmpc-muted mt-2 text-sm">
            Fields marked * are required.
          </p>
          <div className="mt-4">
            <label className="gmpc-label" htmlFor="email">
          Email (optional)
        </label>
        <input
          id="email"
          className="gmpc-input"
          type="email"
          autoComplete="email"
          value={email}
          onChange={(event) => setEmail(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="gender">
          Gender *
        </label>
        <select
          id="gender"
          className="gmpc-input"
          required
          value={gender}
          onChange={(event) => setGender(event.target.value)}
        >
          <option value="">Select gender</option>
          {GENDER_OPTIONS.map((option) => (
            <option key={option} value={option}>
              {option}
            </option>
          ))}
        </select>
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="dateOfBirth">
          Date of birth (optional)
        </label>
        <input
          id="dateOfBirth"
          className="gmpc-input"
          type="date"
          max={maxDate}
          value={dateOfBirth}
          onChange={(event) => setDateOfBirth(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="residentialAddress">
          Residential address / town *
        </label>
        <input
          id="residentialAddress"
          className="gmpc-input"
          required
          autoComplete="street-address"
          value={residentialAddress}
          onChange={(event) => setResidentialAddress(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="emergencyContactName">
          Emergency contact name (optional)
        </label>
        <input
          id="emergencyContactName"
          className="gmpc-input"
          value={emergencyContactName}
          onChange={(event) => setEmergencyContactName(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="emergencyContactPhone">
          Emergency contact phone (optional)
        </label>
        <input
          id="emergencyContactPhone"
          className="gmpc-input"
          type="tel"
          inputMode="tel"
          placeholder="024 123 4567"
          value={emergencyContactPhone}
          onChange={(event) => setEmergencyContactPhone(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="membershipStartDate">
          Membership start date (optional)
        </label>
        <input
          id="membershipStartDate"
          className="gmpc-input"
          type="date"
          max={maxDate}
          value={membershipStartDate}
          onChange={(event) => setMembershipStartDate(event.target.value)}
        />
      </div>

      <h2 className="mt-8 text-xl font-semibold">Additional details (optional)</h2>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="occupation">
          Occupation
        </label>
        <input
          id="occupation"
          className="gmpc-input"
          value={occupation}
          onChange={(event) => setOccupation(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="maritalStatus">
          Marital status
        </label>
        <select
          id="maritalStatus"
          className="gmpc-input"
          value={maritalStatus}
          onChange={(event) => setMaritalStatus(event.target.value)}
        >
          <option value="">Not specified</option>
          {MARITAL_STATUS_OPTIONS.map((option) => (
            <option key={option} value={option}>
              {option}
            </option>
          ))}
        </select>
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="nextOfKinName">
          Next-of-kin name
        </label>
        <input
          id="nextOfKinName"
          className="gmpc-input"
          value={nextOfKinName}
          onChange={(event) => setNextOfKinName(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="nextOfKinPhone">
          Next-of-kin phone
        </label>
        <input
          id="nextOfKinPhone"
          className="gmpc-input"
          type="tel"
          inputMode="tel"
          placeholder="024 123 4567"
          value={nextOfKinPhone}
          onChange={(event) => setNextOfKinPhone(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="nationalId">
          National ID (optional)
        </label>
        <input
          id="nationalId"
          className="gmpc-input"
          value={nationalId}
          onChange={(event) => setNationalId(event.target.value)}
        />
        <p className="gmpc-muted mt-2 text-sm">
          Avoid recording Ghana Card numbers unless the church has a clear
          welfare or legal need.
        </p>
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="membershipType">
          Membership type *
        </label>
        <select
          id="membershipType"
          className="gmpc-input"
          required
          value={membershipType}
          onChange={(event) => setMembershipType(event.target.value)}
        >
          {MEMBERSHIP_TYPES.map((type) => (
            <option key={type.value} value={type.value}>
              {type.label}
            </option>
          ))}
        </select>
      </div>

      <label className="mt-4 flex cursor-pointer items-start gap-3 rounded-xl border border-gmpc-border bg-white p-3">
        <input
          className="mt-1 h-6 w-6 shrink-0 accent-gmpc-primary"
          type="checkbox"
          checked={consentGiven}
          onChange={(event) => setConsentGiven(event.target.checked)}
        />
        <span>
          <span className="block font-semibold">
            Consent to use photo, phone and welfare records
          </span>
          <span className="gmpc-muted block text-sm">
            For welfare administration and member reminders.
          </span>
        </span>
      </label>
        </details>
      )}

      {mode === "public" && (
        <div className="mt-4">
          <label className="gmpc-label" htmlFor="avatar">
            Photo (optional)
          </label>
          <input
            id="avatar"
            className="gmpc-input"
            type="file"
            accept="image/*"
            onChange={(event) => setAvatar(event.target.files?.[0] ?? null)}
          />
          <p className="gmpc-muted mt-2 text-sm">
            Resized on your phone before upload. Stored privately.
          </p>
        </div>
      )}

      {duplicateWarning.length > 0 && (
        <div className="mt-4 rounded-xl border border-amber-300 bg-amber-50 p-4">
          <p className="font-semibold text-amber-900">Possible duplicate</p>
          {duplicateWarning.map((warning) => (
            <p key={warning} className="mt-1 text-base text-amber-900">
              {warning}
            </p>
          ))}
          <p className="mt-2 text-base text-amber-900">
            If this is the same person, no need to register again. Otherwise
            save anyway.
          </p>
          <button
            type="button"
            className="gmpc-button gmpc-button-primary mt-3"
            disabled={busy}
            onClick={() => submit(undefined, true)}
          >
            Save anyway
          </button>
        </div>
      )}

      {error && <p className="gmpc-error mt-4">{error}</p>}

      <button
        className="gmpc-button gmpc-button-primary mt-6 w-full"
        disabled={busy}
      >
        {busy ? "Saving…" : "Register"}
      </button>
    </form>
  );
}
