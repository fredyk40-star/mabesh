import Link from "next/link";
import { connection } from "next/server";

import { ChevronLeftIcon } from "@/components/Icons";
import { RegistrationForm } from "@/components/RegistrationForm";
import { SharePanel } from "@/components/SharePanel";
import { SiteFooter } from "@/components/SiteFooter";
import { SiteHeader } from "@/components/SiteHeader";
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
    <>
      <SiteHeader width="max-w-2xl" />
      <main className="mx-auto w-full max-w-2xl flex-1 px-5 py-8 sm:py-10">
        <Link
          href="/"
          className="inline-flex items-center gap-1 text-base text-gmpc-muted no-underline hover:text-gmpc-primary"
        >
          <ChevronLeftIcon width={18} height={18} />
          GMPC home
        </Link>
        <h1 className="mt-4 text-3xl sm:text-4xl">Register as a member</h1>
        <p className="gmpc-muted mt-2 text-lg">
          Add your details to the GMPC welfare scheme.
        </p>

        <div className="mt-6">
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
      </main>
      <SiteFooter width="max-w-2xl" />
    </>
  );
}
