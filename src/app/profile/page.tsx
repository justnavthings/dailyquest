"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { AppShell } from "@/components/layout/app-shell";
import { ProfileSkeleton } from "@/components/skeletons/page-skeletons";
import { useSessionStore } from "@/store/session-store";
import { useInitData } from "@/store/use-init-data";
import { useThemeStore } from "@/store/theme-store";
import { createClient } from "@/lib/supabase/client";

export default function ProfilePage() {
  const { profile, loading } = useInitData();
  const theme = useThemeStore((s) => s.theme);
  const setTheme = useThemeStore((s) => s.setTheme);
  const router = useRouter();
  const [name, setName] = useState(profile?.display_name ?? "");
  const [saving, setSaving] = useState(false);

  // The profile arrives after the first render, so fill the field once it does.
  const savedName = profile?.display_name ?? "";
  useEffect(() => {
    setName(savedName);
  }, [savedName]);

  if (loading) {
    return (
      <AppShell>
        <ProfileSkeleton />
      </AppShell>
    );
  }

  const save = async () => {
    if (!profile) return;
    setSaving(true);
    const supabase = createClient();
    const { error } = await supabase.from("profiles").update({ display_name: name }).eq("id", profile.id);
    // keep the cached profile in step so the dashboard greeting updates without a reload
    if (!error) useSessionStore.getState().setProfile({ ...profile, display_name: name });
    setSaving(false);
  };

  const signOut = async () => {
    const supabase = createClient();
    await supabase.auth.signOut();
    router.push("/login");
  };

  return (
    <AppShell>
      <div className="px-6 md:px-edge py-10 md:py-16 max-w-2xl mx-auto">
        <h1 className="text-display-xl leading-none mb-16">PROFILE</h1>

        <div className="editorial-rule border-t pt-10 mb-10">
          <label className="text-label-caps uppercase text-ink-muted block mb-2">Display Name</label>
          <input
            value={name}
            onChange={(e) => setName(e.target.value)}
            className="w-full bg-transparent border-b border-outline pb-3 text-lg outline-none focus:border-accent mb-4"
          />
          <button
            onClick={save}
            disabled={saving}
            className="text-label-caps uppercase text-accent"
          >
            {saving ? "Saving…" : "Save Changes"}
          </button>
        </div>

        <div className="editorial-rule border-t pt-10 mb-10">
          <p className="text-label-caps uppercase text-ink-muted block mb-2">Email</p>
          <p className="text-lg">{profile?.email}</p>
        </div>

        <div className="editorial-rule border-t pt-10 mb-10">
          <p className="text-label-caps uppercase text-ink-muted block mb-4">Theme</p>
          <div className="flex gap-4">
            <button
              onClick={() => setTheme("light")}
              className={`px-6 py-3 text-label-caps uppercase border ${
                theme === "light" ? "bg-accent text-on-accent border-accent" : "border-outline"
              }`}
            >
              Light
            </button>
            <button
              onClick={() => setTheme("dark")}
              className={`px-6 py-3 text-label-caps uppercase border ${
                theme === "dark" ? "bg-accent text-on-accent border-accent" : "border-outline"
              }`}
            >
              Dark
            </button>
          </div>
        </div>

        <div className="editorial-rule border-t pt-10">
          <button onClick={signOut} className="text-label-caps uppercase text-error">
            Log Out
          </button>
        </div>
      </div>
    </AppShell>
  );
}
