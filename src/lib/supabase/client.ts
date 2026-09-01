import { createBrowserClient } from "@supabase/ssr";

// Not parametrized with a generated `Database` type yet — run
// `supabase gen types typescript` against your live project and swap this
// back to `createBrowserClient<Database>(...)` for full column-level inference.
export function createClient() {
  return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  );
}
