"use client";

import { useEffect, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";

import { createClient } from "@/lib/supabase/client";

export function ResetPasswordForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const [supabase] = useState(() => createClient());

  const urlError =
    searchParams.get("error_description") ||
    searchParams.get("error") ||
    searchParams.get("error_code");

  const [stage, setStage] = useState<"checking" | "ready" | "expired" | "success">(
    urlError ? "expired" : "checking",
  );
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [email, setEmail] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(
    urlError ? decodeURIComponent(urlError.replace(/\+/g, " ")) : "",
  );
  const [info, setInfo] = useState("");

  useEffect(() => {
    if (urlError) return;

    (async () => {
      const code = searchParams.get("code");
      if (code) {
        const { error: exchangeError } =
          await supabase.auth.exchangeCodeForSession(code);
        if (exchangeError) {
          setError(exchangeError.message);
          setStage("expired");
          return;
        }
      }

      const { data } = await supabase.auth.getSession();
      if (data.session) {
        setStage("ready");
      } else {
        setError("This link is invalid or has expired.");
        setStage("expired");
      }
    })();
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
      setInfo("A new reset link has been sent. Check your email.");
    }
    setBusy(false);
  }

  if (stage === "checking") {
    return <p className="gmpc-muted mt-4 text-base">Checking your link…</p>;
  }

  if (stage === "success") {
    return (
      <div className="gmpc-card">
        <h2 className="text-xl font-semibold">Password updated</h2>
        <p className="gmpc-muted mt-3 text-base">
          Your password has been changed. Sign in with your new password.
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
        <h2 className="text-xl font-semibold">Reset link problem</h2>
        {error && <p className="gmpc-error mt-3">{error}</p>}
        <p className="gmpc-muted mt-3 text-base">
          Request a new link below. Each link works once and expires after about
          one hour.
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
            {busy ? "Sending…" : "Send new reset link"}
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
      <h1 className="text-2xl font-bold">Set a new password</h1>
      <p className="gmpc-muted mt-2 text-base">
        Choose a password of at least 6 characters.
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
        {busy ? "Updating…" : "Update password"}
      </button>
    </form>
  );
}