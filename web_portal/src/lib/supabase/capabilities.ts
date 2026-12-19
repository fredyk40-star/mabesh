import type { SupabaseClient } from "@supabase/supabase-js";

/// True once migration 006 (member profile fields) is applied. Lets the
/// registration form keep working on the older RPC until the SQL is run.
export async function hasProfileFields(
  supabase: SupabaseClient,
): Promise<boolean> {
  try {
    const { error } = await supabase.rpc("gmpc_member_duplicates", {
      p_full_name: "",
      p_phone: "",
    });
    return !error;
  } catch {
    return false;
  }
}
