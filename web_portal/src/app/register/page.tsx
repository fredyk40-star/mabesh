import Link from "next/link";
import { connection } from "next/server";

import { Logo } from "@/components/Logo";
import { RegistrationForm } from "@/components/RegistrationForm";
import { SharePanel } from "@/components/SharePanel";
import { hasProfileFields } from "@/lib/supabase/capabilities";
import { createClient } from "@/lib/supabase/server";

export const instant = false;

export default async function RegisterPage() {
  // Registration availability is read at request time from Supabase.
  await connection();

  const configured = Boolean(
    process.env.NEXT_PUBLIC_SUPABASE_URL &&
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
  );
  let open = false;
  let extendedReady = false;
  if (configured) {
    try {
      const supabase = await createClient();
      const [statusResult, profileFieldsReady] = await Promise.all([
        supabase
          .from("gmpc_registration_status")
          .select("registration_link_active")
          .maybeSingle(),
        hasProfileFields(supabase),
      ]);
      open = statusResult.data?.registration_link_active === true;
      extendedReady = profileFieldsReady;
    } catch {
      open = false;
    }
  }

  return (
    <main className="mx-auto w-full max-w-2xl flex-1 px-5 py-10">
      <div className="flex flex-col items-center text-center">
        <Logo height={90} />
        <h1 className="mt-5 text-2xl font-bold">
          Gentil Ministry &amp; Prayer Camp
        </h1>
        <p className="gmpc-muted mt-1 text-lg">Welfare Registration</p>
      </div>

      <div className="mt-8">
        {!configured ? (
          <div className="gmpc-card">
            <h2 className="text-xl font-semibold">Not configured yet</h2>
            <p className="gmpc-muted mt-3 text-base">
              Add the Supabase environment variables to enable registration.
            </p>
          </div>
        ) : open ? (
          <>
            <RegistrationForm mode="public" extendedReady={extendedReady} />
            <SharePanel />
          </>
        ) : (
          <div className="gmpc-card">
            <h2 className="text-xl font-semibold">Registration is closed</h2>
            <p className="gmpc-muted mt-3 text-base">
              The welfare year has not been opened for new members. Please
              contact the treasurer.
            </p>
          </div>
        )}
      </div>

      <Link href="/" className="gmpc-muted mt-6 block text-base">
        ← Back to GMPC home
      </Link>
    </main>
  );
}
