import { redirect } from "next/navigation";

import { RegistrationForm } from "@/components/RegistrationForm";
import { SignOutButton } from "@/components/SignOutButton";
import { SiteFooter } from "@/components/SiteFooter";
import { SiteHeader } from "@/components/SiteHeader";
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
    <>
      <SiteHeader width="max-w-3xl">
        <SignOutButton />
      </SiteHeader>
      <main className="mx-auto w-full max-w-3xl flex-1 px-5 py-8">
        <div className="no-print">
          <h1 className="text-3xl sm:text-4xl">Volunteer Desk</h1>
          <p className="gmpc-muted mt-1 text-lg">Fast member registration</p>
        </div>

        <ol className="gmpc-steps no-print mt-6">
          {["Enter name & phone", "Pick group", "Save & share code"].map(
            (text, index) => (
              <li key={text}>
                <span className="gmpc-step-number">{index + 1}</span>
                <span className="text-base">{text}</span>
              </li>
            ),
          )}
        </ol>

        <p className="gmpc-muted mt-6 text-base">
          Enter the member’s details from their keypad phone. Volunteers cannot
          see payments, arrears or balances.
        </p>

        <div className="mt-5">
          <RegistrationForm mode="volunteer" extendedReady={extendedReady} />
        </div>
      </main>
      <SiteFooter width="max-w-3xl" />
    </>
  );
}
