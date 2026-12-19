import Link from "next/link";
import { Suspense } from "react";

import { Logo } from "@/components/Logo";
import { ResetPasswordForm } from "@/components/ResetPasswordForm";

export const instant = false;

export default function ResetPasswordPage() {
  return (
    <main className="mx-auto flex w-full max-w-lg flex-1 flex-col items-center px-5 py-10">
      <Logo height={90} />
      <div className="mt-8 w-full">
        <Suspense fallback={<p className="gmpc-muted mt-4 text-base">Loading…</p>}>
          <ResetPasswordForm />
        </Suspense>
      </div>
      <Link href="/" className="gmpc-muted mt-6 text-base">
        ← Back to GMPC home
      </Link>
    </main>
  );
}