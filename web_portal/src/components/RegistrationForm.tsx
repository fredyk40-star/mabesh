"use client";

import { useState } from "react";

import { MEMBER_GROUPS, OTHER_GROUP } from "@/lib/memberGroups";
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

export function RegistrationForm({ mode }: { mode: "public" | "volunteer" }) {
  const [supabase] = useState(() => createClient());
  const [fullName, setFullName] = useState("");
  const [phone, setPhone] = useState("");
  const [groupChoice, setGroupChoice] = useState("");
  const [customGroup, setCustomGroup] = useState("");
  const [avatar, setAvatar] = useState<File | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [code, setCode] = useState("");
  const [copied, setCopied] = useState(false);

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    setError("");
    setCode("");
    setCopied(false);

    const chosenGroup =
      groupChoice === OTHER_GROUP ? customGroup.trim() : groupChoice;
    if (groupChoice === OTHER_GROUP && !chosenGroup) {
      setError("Enter the group name or choose a group.");
      return;
    }
    setBusy(true);

    try {
      const trimmedPhone = phone.trim();
      if (trimmedPhone) {
        // Advisory duplicate check. A missing function (migration not applied
        // yet) returns an error, which we ignore so registration still works.
        const { data: taken, error: takenError } = await supabase.rpc(
          "gmpc_phone_taken",
          { p_phone: trimmedPhone },
        );
        if (!takenError && taken === true) {
          setError(
            "A member with this phone is already registered. Please contact the treasurer.",
          );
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

      const rpcName =
        mode === "public"
          ? "gmpc_register_member"
          : "gmpc_staff_register_member";
      const args =
        mode === "public"
          ? {
              p_full_name: fullName.trim(),
              p_phone: phone.trim() || null,
              p_group_name: chosenGroup || null,
              p_photo_url: photoUrl,
            }
          : {
              p_full_name: fullName.trim(),
              p_phone: phone.trim() || null,
              p_group_name: chosenGroup || null,
            };

      const { data, error: rpcError } = await supabase.rpc(rpcName, args);
      if (rpcError) throw rpcError;

      const rows = Array.isArray(data) ? data : [data];
      const memberCode = (rows[0] as { member_code?: string } | null)
        ?.member_code;
      setCode(memberCode ?? "Saved");
      setFullName("");
      setPhone("");
      setGroupChoice("");
      setCustomGroup("");
      setAvatar(null);
    } catch {
      setError("Could not save the member. Please try again.");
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
          <p className="text-lg font-semibold">You are registered.</p>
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
            Keep this code. Your payments will be recorded against it.
          </p>
        </div>
      )}

      <div className="mt-6">
        <label className="gmpc-label" htmlFor="fullName">
          Full Name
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
          Phone
        </label>
        <input
          id="phone"
          className="gmpc-input"
          type="tel"
          inputMode="tel"
          value={phone}
          onChange={(event) => setPhone(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="groupName">
          Group Name (optional)
        </label>
        <select
          id="groupName"
          className="gmpc-input"
          value={groupChoice}
          onChange={(event) => setGroupChoice(event.target.value)}
        >
          <option value="">Not specified</option>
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

      {error && <p className="gmpc-error mt-4">{error}</p>}

      <button className="gmpc-button gmpc-button-primary mt-6 w-full" disabled={busy}>
        {busy ? "Saving…" : "Register"}
      </button>
    </form>
  );
}
