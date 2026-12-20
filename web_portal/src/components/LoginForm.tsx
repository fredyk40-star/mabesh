"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";

import { LockIcon } from "@/components/Icons";
import { createClient } from "@/lib/supabase/client";
import { getCurrentRole, homeForRole } from "@/lib/supabase/roles";

export function LoginForm({ next }: { next?: string }) {
  const router = useRouter();
  const [supabase] = useState(() => createClient());
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  async function signIn(event: React.FormEvent) {
    event.preventDefault();
    setBusy(true);
    setError("");

    const { error: signInError } = await supabase.auth.signInWithPassword({
      email: email.trim(),
      password,
    });
    if (signInError) {
      setError("Check your email and password.");
      setBusy(false);
      return;
    }

    const role = await getCurrentRole(supabase);
    if (!role) {
      await supabase.auth.signOut();
      setError("This account is not enrolled as GMPC staff.");
      setBusy(false);
      return;
    }

    const destination =
      next && next.startsWith("/") && !next.startsWith("//")
        ? next
        : homeForRole(role);
    router.push(destination);
    router.refresh();
  }

  return (
    <form onSubmit={signIn} className="gmpc-card w-full">
      <span className="gmpc-icon-tile">
        <LockIcon />
      </span>
      <h1 className="mt-4 text-3xl">Staff sign in</h1>
      <p className="gmpc-muted mt-2 text-base">
        For GMPC staff accounts (volunteer, oversight or treasurer). There is
        no public sign-up.
      </p>

      <div className="mt-6">
        <label className="gmpc-label" htmlFor="email">
          Email
        </label>
        <input
          id="email"
          className="gmpc-input"
          type="email"
          autoComplete="email"
          required
          value={email}
          onChange={(event) => setEmail(event.target.value)}
        />
      </div>

      <div className="mt-4">
        <label className="gmpc-label" htmlFor="password">
          Password
        </label>
        <div className="relative">
          <input
            id="password"
            className="gmpc-input gmpc-input-with-action"
            type={showPassword ? "text" : "password"}
            autoComplete="current-password"
            required
            value={password}
            onChange={(event) => setPassword(event.target.value)}
          />
          <button
            type="button"
            className="absolute right-2 top-1/2 -translate-y-1/2 rounded-lg px-3 py-2 text-base font-semibold text-gmpc-primary hover:bg-gmpc-surface"
            aria-pressed={showPassword}
            onClick={() => setShowPassword((current) => !current)}
          >
            {showPassword ? "Hide" : "Show"}
          </button>
        </div>
      </div>

      {error && (
        <p className="gmpc-error mt-4" role="alert">
          {error}
        </p>
      )}

      <button
        className="gmpc-button gmpc-button-primary mt-6 w-full"
        disabled={busy}
      >
        {busy ? "Signing in…" : "Sign in"}
      </button>
    </form>
  );
}
