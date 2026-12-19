import Link from "next/link";
import { redirect } from "next/navigation";

import { Logo } from "@/components/Logo";
import { RegistrationForm } from "@/components/RegistrationForm";
import { SignOutButton } from "@/components/SignOutButton";
import { hasProfileFields } from "@/lib/supabase/capabilities";
import { createClient } from "@/lib/supabase/server";
import { getCurrentRole } from "@/lib/supabase/roles";

// Role is read from the session cookie at request time.
export const instant = false;

export default async function VolunteerPage() {
  let role: Awaited<ReturnType<typeof getCurrentRole>> = null;
  let extendedReady = false;
  try {
    const supabase = await createClient();
    role = await getCurrentRole(supabase);
    if (role === "volunteer") {
      extendedReady = await hasProfileFields(supabase);
    }
  } catch {
    role = null;
  }
  if (!role) redirect("/login?next=/volunteer");
  if (role !== "volunteer") redirect("/oversight");

  return (
    <main className="mx-auto w-full max-w-3xl flex-1 px-5 py-8">
      <div className="no-print flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-4 animate-fade-in">
          <Logo height={60} />
          <div>
            <h1 className="text-2xl font-bold">Volunteer Desk</h1>
            <p className="gmpc-muted text-base">Fast member registration</p>
          </div>
        </div>
        <SignOutButton />
      </div>

      <div className="no-print mt-6 grid gap-4 sm:grid-cols-3">
        {[
          { label: "Step 1", text: "Enter name & phone" },
          { label: "Step 2", text: "Pick group" },
          { label: "Step 3", text: "Save & share code" },
        ].map((item, index) => (
          <div
            key={item.label}
            className="gmpc-card gmpc-card-hover animate-fade-in text-center"
            style={{ animationDelay: `${index * 80}ms` }}
          >
            <p className="text-sm font-semibold text-gmpc-primary">
              {item.label}
            </p>
            <p className="gmpc-muted mt-1 text-sm">{item.text}</p>
          </div>
        ))}
      </div>

      <p className="gmpc-muted mt-6 text-base">
        Enter the member’s details from their keypad phone. Volunteers cannot
        see payments, arrears or balances.
      </p>

      <div className="mt-5 animate-slide-in">
        <RegistrationForm mode="volunteer" extendedReady={extendedReady} />
      </div>

      <Link
        href="/"
        className="gmpc-muted mt-6 inline-flex items-center gap-2 text-base transition hover:text-gmpc-primary"
      >
        ← Back to GMPC home
      </Link>
    </main>
  );
}
