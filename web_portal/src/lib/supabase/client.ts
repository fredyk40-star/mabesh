import { createBrowserClient } from "@supabase/ssr";

/// Browser client for client components. Uses the public anon key; all
/// access control is enforced by the RLS policies in supabase/migrations.
export function createClient() {
  return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
  );
}
