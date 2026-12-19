import { createServerClient } from "@supabase/ssr";
import type { EmailOtpType } from "@supabase/supabase-js";
import { cookies } from "next/headers";
import { NextResponse, type NextRequest } from "next/server";

/// Handles Supabase email links (invite, recovery, magic link, signup).
///
/// Supports both:
///   - `?token_hash=...&type=invite` (recommended email-template flow)
///   - `?code=...` (PKCE flow)
///
/// Invite/recovery links land on `/reset-password` so the person can set a
/// password. Everything else goes to `next` or `/login`.
export async function GET(request: NextRequest) {
  const { searchParams, origin } = new URL(request.url);
  const tokenHash = searchParams.get("token_hash");
  const type = searchParams.get("type") as EmailOtpType | null;
  const code = searchParams.get("code");
  const next = safeNext(searchParams.get("next"));

  const isInvite = type === "invite";
  const isRecovery = type === "recovery";
  const isPasswordFlow = isInvite || isRecovery;

  const cookieStore = await cookies();
  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return cookieStore.getAll();
        },
        setAll(cookiesToSet) {
          for (const { name, value, options } of cookiesToSet) {
            cookieStore.set(name, value, options);
          }
        },
      },
    },
  );

  let errorMessage: string | null = null;

  if (tokenHash && type) {
    const { error } = await supabase.auth.verifyOtp({
      type,
      token_hash: tokenHash,
    });
    if (error) errorMessage = error.message;
  } else if (code) {
    const { error } = await supabase.auth.exchangeCodeForSession(code);
    if (error) errorMessage = error.message;
  } else {
    errorMessage = "This link is missing its token. Request a new link.";
  }

  if (errorMessage) {
    const target = new URL(
      isPasswordFlow ? "/reset-password" : "/login",
      origin,
    );
    target.searchParams.set("error", errorMessage);
    if (isInvite) target.searchParams.set("mode", "invite");
    return NextResponse.redirect(target);
  }

  if (isInvite) {
    return NextResponse.redirect(new URL("/reset-password?mode=invite", origin));
  }
  if (isRecovery) {
    return NextResponse.redirect(new URL("/reset-password", origin));
  }
  return NextResponse.redirect(new URL(next ?? "/login", origin));
}

/// Only allow same-origin relative paths.
function safeNext(value: string | null): string | null {
  if (!value) return null;
  if (!value.startsWith("/") || value.startsWith("//")) return null;
  return value;
}
