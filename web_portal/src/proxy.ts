import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";

/// Refreshes the Supabase session cookie on every request and blocks
/// signed-out visitors from the staff desks. The pages still re-check the
/// staff role server-side; this is the first line of defence.
export async function proxy(request: NextRequest) {
  let response = NextResponse.next({ request });

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return request.cookies.getAll();
        },
        setAll(cookiesToSet) {
          for (const { name, value } of cookiesToSet) {
            request.cookies.set(name, value);
          }
          response = NextResponse.next({ request });
          for (const { name, value, options } of cookiesToSet) {
            response.cookies.set(name, value, options);
          }
        },
      },
    },
  );

  // Touching getUser() also refreshes an expired access token.
  const {
    data: { user },
  } = await supabase.auth.getUser();

  const path = request.nextUrl.pathname;
  const isProtected =
    path === "/volunteer" ||
    path.startsWith("/volunteer/") ||
    path === "/oversight" ||
    path.startsWith("/oversight/");

  if (isProtected && !user) {
    const url = request.nextUrl.clone();
    url.pathname = "/login";
    url.search = "";
    url.searchParams.set("next", path);
    return NextResponse.redirect(url);
  }

  return response;
}

// Only the staff desks and the auth screens need a refreshed session cookie.
// Keeping the public pages (/ and /register) out of the proxy avoids an extra
// Supabase round-trip on the landing and registration links.
export const config = {
  matcher: [
    "/volunteer/:path*",
    "/oversight/:path*",
    "/login",
    "/reset-password",
    "/auth/:path*",
  ],
};
