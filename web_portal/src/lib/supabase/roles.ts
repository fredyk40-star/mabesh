import type { SupabaseClient } from "@supabase/supabase-js";

export type GmpcRole = "treasurer" | "volunteer" | "oversight";

/// Reads the signed-in user's active staff role from staff_users.
/// Returns null when signed out or not enrolled as staff.
export async function getCurrentRole(
  supabase: SupabaseClient,
): Promise<GmpcRole | null> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) return null;

  const { data } = await supabase
    .from("staff_users")
    .select("role")
    .eq("id", user.id)
    .eq("is_active", true)
    .maybeSingle();

  const role = data?.role;
  return role === "treasurer" || role === "volunteer" || role === "oversight"
    ? role
    : null;
}

/// Where each role lands after signing in.
export function homeForRole(role: GmpcRole): string {
  return role === "volunteer" ? "/volunteer" : "/oversight";
}
