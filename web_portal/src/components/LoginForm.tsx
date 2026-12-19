"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";

import { createClient } from "@/lib/supabase/client";
import { getCurrentRole, homeForRole } from "@/lib/supabase/roles";

export function LoginForm({ next }: { next?: string }) {
  const router = useRouter();
  const [supabase] = useState(() => createClient());
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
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
    <form onSubmit={signIn} className="gmpc-card mx-auto w-full max-w-lg">
      <h1 className="text-2xl font-bold">Staff Sign In</h1>
      <p className="gmpc-muted mt-2 text-base">
        This page is for GMPC staff accounts (volunteer, oversight or
        treasurer). There is no public sign-up.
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
        <input
          id="password"
          className="gmpc-input"
          type="password"
          autoComplete="current-password"
          required
          value={password}
          onChange={(event) => setPassword(event.target.value)}
        />
      </div>

      {error && <p className="gmpc-error mt-4">{error}</p>}

      <button className="gmpc-button gmpc-button-primary mt-6 w-full" disabled={busy}>
        {busy ? "Signing in…" : "Sign In →"}
      </button>
    </form>
  );
}
