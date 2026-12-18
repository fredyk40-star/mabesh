import { redirect } from "next/navigation";

import { Logo } from "@/components/Logo";
import { OversightDashboard } from "@/components/OversightDashboard";
import {
  type MemberRow,
  type PaymentRow,
  type SettingRow,
  type StaffRow,
} from "@/components/OversightDashboard";
import { SignOutButton } from "@/components/SignOutButton";
import { createClient } from "@/lib/supabase/server";
import { getCurrentRole } from "@/lib/supabase/roles";

// Session and year search param are read at request time.
export const instant = false;

export default async function OversightPage({
  searchParams,
}: {
  searchParams: Promise<{ year?: string }>;
}) {
  let role: Awaited<ReturnType<typeof getCurrentRole>> = null;
  let supabase: Awaited<ReturnType<typeof createClient>> | null = null;
  try {
    supabase = await createClient();
    role = await getCurrentRole(supabase);
  } catch {
    role = null;
  }
  if (!role) redirect("/login?next=/oversight");
  if (role === "volunteer") redirect("/volunteer");
  if (!supabase) redirect("/login?next=/oversight");

  const requested = (await searchParams).year;
  const year = Number(requested) || new Date().getFullYear();

  const [settingsResult, membersResult, paymentsResult, staffResult] =
    await Promise.all([
      supabase
        .from("welfare_settings")
        .select("year, monthly_amount, annual_target, carry_over_arrears")
        .order("year", { ascending: true }),
      supabase
        .from("members")
        .select("id, member_code, full_name, phone, group_name, status")
        .order("full_name", { ascending: true }),
      supabase
        .from("welfare_payments")
        .select(
          "id, member_id, year, month, amount, status, void_reason, recorded_by, created_at, updated_at",
        )
        .in("year", [year, year - 1]),
      supabase.from("staff_users").select("id, email, role"),
    ]);

  const settings = (settingsResult.data ?? []) as SettingRow[];
  const members = (membersResult.data ?? []) as MemberRow[];
  const payments = (paymentsResult.data ?? []) as PaymentRow[];
  const staff = (staffResult.data ?? []) as StaffRow[];
  const years = settings.length
    ? settings.map((item) => item.year)
    : [year];

  return (
    <main className="mx-auto w-full max-w-6xl flex-1 px-5 py-8">
      <div className="no-print flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-4">
          <Logo height={70} />
          <div>
            <h1 className="text-xl font-bold">GMPC Welfare</h1>
            <p className="gmpc-muted text-base">
              Gentil Ministry &amp; Prayer Camp
            </p>
          </div>
        </div>
        <SignOutButton />
      </div>

      <div className="mt-8">
        <OversightDashboard
          year={year}
          years={years}
          settings={settings}
          members={members}
          payments={payments}
          staff={staff}
          role={role}
        />
      </div>
    </main>
  );
}
