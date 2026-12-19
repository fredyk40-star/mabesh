"use client";

import { useEffect, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";

import { createClient } from "@/lib/supabase/client";
import {
  getCurrentRole,
  type GmpcRole,
} from "@/lib/supabase/roles";

type Stage = "checking" | "ready" | "expired" | "success";

export function ResetPasswordForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const [supabase] = useState(() => createClient());

  const isInvite = searchParams.get("mode") === "invite";

  const urlError =
    searchParams.get("error_description") ||
    searchParams.get("error") ||
    searchParams.get("error_code");

  const [stage, setStage] = useState<Stage>(
    urlError ? "expired" : "checking",
  );
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [email, setEmail] = useState("");
  const [busy, setBusy] = useState(false);
  const [role, setRole] = useState<GmpcRole | null>(null);
  const [error, setError] = useState(
    urlError ? decodeURIComponent(urlError.replace(/\+/g, " ")) : "",
  );
  const [info, setInfo] = useState("");

  useEffect(() => {
    if (urlError) return;

    let cancelled = false;

    (async () => {
      const code = searchParams.get("code");
      if (code) {
        const { error: exchangeError } =
          await supabase.auth.exchangeCodeForSession(code);
        if (exchangeError) {
          if (!cancelled) {
            setError(exchangeError.message);
            setStage("expired");
          }
          return;
        }
      }

      // The Supabase browser client picks up hash tokens asynchronously, so
      // give it a moment before declaring the link dead.
      const session = await waitForSession(supabase);
      if (cancelled) return;
      if (session) {
        setStage("ready");
      } else {
        setError("This link is invalid or has expired.");
        setStage("expired");
      }
    })();

    return () => {
      cancelled = true;
    };
  }, [searchParams, supabase, urlError]);

  async function submitNewPassword(event: React.FormEvent) {
    event.preventDefault();
    setError("");
    if (password.length < 6) {
      setError("Password must be at least 6 characters.");
      return;
    }
    if (password !== confirm) {
      setError("Passwords do not match.");
      return;
    }
    setBusy(true);
    const { error: updateError } = await supabase.auth.updateUser({
      password,
    });
    if (updateError) {
      setError(updateError.message);
      setBusy(false);
      return;
    }
    if (isInvite) {
      setRole(await getCurrentRole(supabase));
    }
    await supabase.auth.signOut();
    setStage("success");
    setBusy(false);
  }

  async function requestNewLink(event: React.FormEvent) {
    event.preventDefault();
    setError("");
    setInfo("");
    if (!email.trim()) {
      setError("Enter your email first.");
      return;
    }
    setBusy(true);
    const redirectTo =
      typeof window !== "undefined"
        ? `${window.location.origin}/reset-password`
        : undefined;
    const { error: resetError } = await supabase.auth.resetPasswordForEmail(
      email.trim(),
      { redirectTo },
    );
    if (resetError) {
      setError(resetError.message);
    } else {
      setInfo("A new link has been sent. Check your email.");
    }
    setBusy(false);
  }

  if (stage === "checking") {
    return <p className="gmpc-muted mt-4 text-base">Checking your link…</p>;
  }

  if (stage === "success") {
    return (
      <div className="gmpc-card">
        <h2 className="text-xl font-semibold">
          {isInvite ? "Staff account ready" : "Password updated"}
        </h2>
        <p className="gmpc-muted mt-3 text-base">
          {isInvite
            ? role
              ? `Your password is set. Sign in to open the ${role} desk.`
              : "Your password is set, but this email is not enrolled as GMPC staff yet. Ask the treasurer to add you, then sign in."
            : "Your password has been changed. Sign in with your new password."}
        </p>
        <button
          className="gmpc-button gmpc-button-primary mt-6 w-full"
          onClick={() => router.push("/login")}
        >
          Go to sign in
        </button>
      </div>
    );
  }

  if (stage === "expired") {
    return (
      <div className="gmpc-card">
        <h2 className="text-xl font-semibold">
          {isInvite ? "Invite link problem" : "Reset link problem"}
        </h2>
        {error && <p className="gmpc-error mt-3">{error}</p>}
        <p className="gmpc-muted mt-3 text-base">
          {isInvite
            ? "This invite is invalid, already used or expired. Ask the treasurer to send a new invite. If your account already exists, request a reset link below."
            : "Request a new link below. Each link works once and expires after about one hour."}
        </p>
        <form onSubmit={requestNewLink} className="mt-4">
          <label className="gmpc-label" htmlFor="reset-email">
            Email
          </label>
          <input
            id="reset-email"
            className="gmpc-input"
            type="email"
            autoComplete="email"
            required
            value={email}
            onChange={(event) => setEmail(event.target.value)}
          />
          {info && <p className="mt-3 text-base text-green-700">{info}</p>}
          <button
            className="gmpc-button gmpc-button-primary mt-4 w-full"
            disabled={busy}
          >
            {busy ? "Sending…" : "Send new link"}
          </button>
        </form>
        <a href="/login" className="gmpc-muted mt-4 block text-base">
          ← Back to sign in
        </a>
      </div>
    );
  }

  return (
    <form onSubmit={submitNewPassword} className="gmpc-card">
      <h1 className="text-2xl font-bold">
        {isInvite ? "Welcome to GMPC" : "Set a new password"}
      </h1>
      <p className="gmpc-muted mt-2 text-base">
        {isInvite
          ? "Set a password for your staff account to finish accepting the invite."
          : "Choose a password of at least 6 characters."}
      </p>

      <div className="mt-6">
        <label className="gmpc-label" htmlFor="new-password">
          New password
        </label>
        <input
          id="new-password"
          className="gmpc-input"
          type="password"
          autoComplete="new-password"
          required
          value={password}
          onChange={(event) => setPassword(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="confirm-password">
          Confirm password
        </label>
        <input
          id="confirm-password"
          className="gmpc-input"
          type="password"
          autoComplete="new-password"
          required
          value={confirm}
          onChange={(event) => setConfirm(event.target.value)}
        />
      </div>

      {error && <p className="gmpc-error mt-4">{error}</p>}

      <button
        className="gmpc-button gmpc-button-primary mt-6 w-full"
        disabled={busy}
      >
        {busy
          ? "Updating…"
          : isInvite
            ? "Set password & finish"
            : "Update password"}
      </button>
    </form>
  );
}

async function waitForSession(
  supabase: ReturnType<typeof createClient>,
  attempts = 8,
) {
  for (let attempt = 0; attempt < attempts; attempt += 1) {
    const { data } = await supabase.auth.getSession();
    if (data.session) return data.session;
    await new Promise((resolve) => setTimeout(resolve, 250));
  }
  return null;
}
