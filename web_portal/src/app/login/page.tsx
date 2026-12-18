import Link from "next/link";

import { LoginForm } from "@/components/LoginForm";
import { Logo } from "@/components/Logo";

export const instant = false;

export default async function LoginPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string; error?: string }>;
}) {
  const { next, error } = await searchParams;

  return (
    <main className="mx-auto flex w-full max-w-lg flex-1 flex-col items-center px-5 py-10">
      <Logo height={90} />
      <div className="mt-8 w-full">
        <LoginForm next={next} />
      </div>
      {error && <p className="gmpc-error mt-4">{error}</p>}
      <Link href="/" className="gmpc-muted mt-6 text-base">
        ← Back to GMPC home
      </Link>
    </main>
  );
}
