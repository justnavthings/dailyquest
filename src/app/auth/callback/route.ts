import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";

export async function GET(request: Request) {
  const { searchParams, origin } = new URL(request.url);
  const code = searchParams.get("code");
  // `next` comes from the URL, so only accept a plain same-site path. Anything
  // else (e.g. "@evil.com" or "//evil.com") would redirect off-site after login.
  const requested = searchParams.get("next") ?? "";
  const next = /^\/(?![\/\\])/.test(requested) ? requested : "/dashboard";

  if (code) {
    const supabase = await createClient();
    await supabase.auth.exchangeCodeForSession(code);
  }

  return NextResponse.redirect(`${origin}${next}`);
}
