"use client";

import { useEffect } from "react";
import { useRouter } from "next/navigation";

import { createClient } from "@/lib/supabase/client";

/// Catches Supabase auth links that land on any page with a hash fragment
/// (`#access_token=...&type=invite`), lets the browser client store the
/// session, then sends the person to the password screen.
///
/// This makes the default Supabase invite/recovery emails work even before
/// the email templates are pointed at `/auth/confirm`.
export function AuthHashHandler() {
  const router = useRouter();

  useEffect(() => {
    const rawHash = window.location.hash;
    if (!rawHash || !rawHash.includes("access_token")) return;

    const params = new URLSearchParams(rawHash.replace(/^#/, ""));
    const type = params.get("type");
    if (type !== "invite" && type !== "recovery") return;

    let cancelled = false;
    const supabase = createClient();

    (async () => {
      // getSession() waits for the client to read the hash; retry briefly
      // in case the URL detection finishes after the first tick.
      for (let attempt = 0; attempt < 8; attempt += 1) {
        const { data } = await supabase.auth.getSession();
        if (data.session) {
          if (cancelled) return;
          window.history.replaceState(
            null,
            "",
            window.location.pathname + window.location.search,
          );
          router.replace(
            type === "invite"
              ? "/reset-password?mode=invite"
              : "/reset-password",
          );
          return;
        }
        await new Promise((resolve) => setTimeout(resolve, 250));
      }
    })();

    return () => {
      cancelled = true;
    };
  }, [router]);

  return null;
}
