import { LoginForm } from "@/components/LoginForm";
import { SiteFooter } from "@/components/SiteFooter";
import { SiteHeader } from "@/components/SiteHeader";

export const instant = false;

export default async function LoginPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string; error?: string }>;
}) {
  const { next, error } = await searchParams;

  return (
    <>
      <SiteHeader width="max-w-lg" />
      <main className="mx-auto flex w-full max-w-lg flex-1 flex-col px-5 py-10">
        <LoginForm next={next} />
        {error && (
          <p className="gmpc-error mt-4" role="alert">
            {error}
          </p>
        )}
      </main>
      <SiteFooter width="max-w-lg" />
    </>
  );
}
