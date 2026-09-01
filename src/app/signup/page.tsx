"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

export default function SignupPage() {
  const router = useRouter();
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [done, setDone] = useState(false);

  const handleSignup = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null);
    const supabase = createClient();
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      options: { data: { display_name: name } },
    });
    setLoading(false);
    if (error) {
      setError(error.message);
      return;
    }
    if (data.session) {
      router.push("/dashboard");
      router.refresh();
    } else {
      setDone(true);
    }
  };

  const handleGoogle = async () => {
    const supabase = createClient();
    await supabase.auth.signInWithOAuth({
      provider: "google",
      options: { redirectTo: `${window.location.origin}/auth/callback` },
    });
  };

  if (done) {
    return (
      <div className="min-h-screen flex items-center justify-center px-8">
        <div className="max-w-sm text-center">
          <h1 className="text-headline-md mb-4">CHECK YOUR EMAIL</h1>
          <p className="text-ink-muted">
            We sent a confirmation link to <span className="text-ink">{email}</span>. Confirm it, then log in.
          </p>
          <Link href="/login" className="inline-block mt-8 text-label-caps uppercase text-accent">
            Back To Login →
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen grid md:grid-cols-2">
      <div className="flex flex-col justify-between px-8 md:px-edge py-12 md:py-16 border-b md:border-b-0 md:border-r editorial-rule">
        <div>
          <h1 className="text-display-xl">
            DAILY
            <br />
            QUEST
          </h1>
          <p className="mt-8 text-label-caps uppercase text-ink-muted leading-relaxed max-w-xs">
            Track every subject.
            <br />
            Every day.
            <br />
            Every chapter.
          </p>
        </div>
      </div>

      <div className="flex items-center px-8 md:px-16 py-16">
        <div className="w-full max-w-sm">
          <p className="text-label-caps uppercase text-ink-muted mb-2">Start your system</p>
          <h2 className="text-headline-md mb-10">Create Account</h2>

          <form onSubmit={handleSignup} className="space-y-6">
            <div>
              <label className="text-label-caps uppercase text-ink-muted block mb-2">Name</label>
              <input
                required
                value={name}
                onChange={(e) => setName(e.target.value)}
                className="w-full bg-transparent border-b border-outline pb-3 text-lg outline-none focus:border-accent transition-colors"
              />
            </div>
            <div>
              <label className="text-label-caps uppercase text-ink-muted block mb-2">Email</label>
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className="w-full bg-transparent border-b border-outline pb-3 text-lg outline-none focus:border-accent transition-colors"
              />
            </div>
            <div>
              <label className="text-label-caps uppercase text-ink-muted block mb-2">Password</label>
              <input
                type="password"
                required
                minLength={6}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="w-full bg-transparent border-b border-outline pb-3 text-lg outline-none focus:border-accent transition-colors"
              />
            </div>

            {error && <p className="text-error text-sm">{error}</p>}

            <button
              type="submit"
              disabled={loading}
              className="w-full bg-accent text-on-accent py-4 text-label-caps uppercase tracking-widest hover:opacity-90 transition-opacity disabled:opacity-50"
            >
              {loading ? "Creating…" : "Create Account"}
            </button>
          </form>

          <button
            onClick={handleGoogle}
            className="w-full mt-4 border border-outline py-4 text-label-caps uppercase tracking-widest hover:bg-surface-container transition-colors"
          >
            Continue With Google
          </button>

          <p className="mt-10 text-label-caps uppercase text-ink-muted">
            Already have an account?{" "}
            <Link href="/login" className="text-accent">
              Log In →
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
}
