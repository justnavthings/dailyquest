"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null);
    const supabase = createClient();
    const { error } = await supabase.auth.signInWithPassword({ email, password });
    setLoading(false);
    if (error) {
      setError(error.message);
      return;
    }
    router.push("/dashboard");
    router.refresh();
  };

  const handleGoogle = async () => {
    const supabase = createClient();
    await supabase.auth.signInWithOAuth({
      provider: "google",
      options: { redirectTo: `${window.location.origin}/auth/callback` },
    });
  };

  return (
    <div className="min-h-screen grid md:grid-cols-2">
      {/* Editorial hero panel */}
      <div className="flex flex-col justify-between px-8 md:px-edge py-12 md:py-16 border-b md:border-b-0 md:border-r editorial-rule">
        <div>
          <h1 className="text-display-xl">
            DAILY
            <br />
            QUEST
          </h1>
          <p className="mt-8 text-label-caps uppercase text-ink-muted leading-relaxed max-w-xs">
            Your preparation.
            <br />
            Your system.
            <br />
            Your progress.
          </p>
        </div>
        <p className="hidden md:block text-label-caps uppercase text-ink-muted">
          Day → Tasks → Completion → Progress
        </p>
      </div>

      {/* Form panel */}
      <div className="flex items-center px-8 md:px-16 py-16">
        <div className="w-full max-w-sm">
          <p className="text-label-caps uppercase text-ink-muted mb-2">Welcome back</p>
          <h2 className="text-headline-md mb-10">Log In</h2>

          <form onSubmit={handleLogin} className="space-y-6">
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
              {loading ? "Logging in…" : "Login"}
            </button>
          </form>

          <button
            onClick={handleGoogle}
            className="w-full mt-4 border border-outline py-4 text-label-caps uppercase tracking-widest hover:bg-surface-container transition-colors"
          >
            Continue With Google
          </button>

          <p className="mt-10 text-label-caps uppercase text-ink-muted">
            New here?{" "}
            <Link href="/signup" className="text-accent">
              Create Account →
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
}
