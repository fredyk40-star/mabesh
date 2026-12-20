import { Suspense } from "react";

import { ResetPasswordForm } from "@/components/ResetPasswordForm";
import { SiteFooter } from "@/components/SiteFooter";
import { SiteHeader } from "@/components/SiteHeader";

export const instant = false;

export default function ResetPasswordPage() {
  return (
    <>
      <SiteHeader width="max-w-lg" />
      <main className="mx-auto flex w-full max-w-lg flex-1 flex-col px-5 py-10">
        <Suspense
          fallback={<p className="gmpc-muted mt-4 text-base">Loading…</p>}
        >
          <ResetPasswordForm />
        </Suspense>
      </main>
      <SiteFooter width="max-w-lg" />
    </>
  );
}
