"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";

import { createClient } from "@/lib/supabase/client";

export function SignOutButton() {
  const router = useRouter();
  const [supabase] = useState(() => createClient());
  const [busy, setBusy] = useState(false);

  return (
    <button
      type="button"
      className="gmpc-button gmpc-button-outline gmpc-button-sm"
      disabled={busy}
      onClick={async () => {
        setBusy(true);
        await supabase.auth.signOut();
        router.push("/login");
        router.refresh();
      }}
    >
      {busy ? "Signing out…" : "Sign Out"}
    </button>
  );
}
