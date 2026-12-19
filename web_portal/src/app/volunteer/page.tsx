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
    <main className="mx-auto w-full max-w-2xl flex-1 px-5 py-8">
      <div className="no-print flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-4">
          <Logo height={70} />
          <div>
            <h1 className="text-xl font-bold">Volunteer Desk</h1>
            <p className="gmpc-muted text-base">Registration only</p>
          </div>
        </div>
        <SignOutButton />
      </div>

      <p className="gmpc-muted mt-6 text-base">
        Enter the member’s details from their keypad phone. Volunteers cannot
        see payments, arrears or balances.
      </p>

      <div className="mt-5">
        <RegistrationForm mode="volunteer" extendedReady={extendedReady} />
      </div>

      <Link href="/" className="gmpc-muted mt-6 block text-base">
        ← Back to GMPC home
      </Link>
    </main>
  );
}
