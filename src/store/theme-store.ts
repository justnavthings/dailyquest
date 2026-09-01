"use client";

import { create } from "zustand";
import { createClient } from "@/lib/supabase/client";
import type { Theme } from "@/types/database";

interface ThemeState {
  theme: Theme;
  hydrated: boolean;
  hydrate: () => Promise<void>;
  toggle: () => Promise<void>;
  setTheme: (t: Theme) => Promise<void>;
}

function applyToDocument(theme: Theme) {
  if (typeof document === "undefined") return;
  document.documentElement.classList.toggle("dark", theme === "dark");
}

export const useThemeStore = create<ThemeState>((set, get) => ({
  theme: "light",
  hydrated: false,

  hydrate: async () => {
    if (get().hydrated) return;
    // Fall back to localStorage immediately so there's no flash, then reconcile with the DB.
    const local = (typeof window !== "undefined" && localStorage.getItem("nq-theme")) as Theme | null;
    if (local === "light" || local === "dark") {
      set({ theme: local });
      applyToDocument(local);
    }

    const supabase = createClient();
    const { data: auth } = await supabase.auth.getUser();
    if (auth.user) {
      const { data } = await supabase
        .from("user_preferences")
        .select("theme")
        .eq("user_id", auth.user.id)
        .maybeSingle();
      const theme = (data?.theme as Theme) ?? local ?? "light";
      set({ theme, hydrated: true });
      applyToDocument(theme);
      localStorage.setItem("nq-theme", theme);
    } else {
      set({ hydrated: true });
    }
  },

  setTheme: async (theme) => {
    set({ theme });
    applyToDocument(theme);
    if (typeof window !== "undefined") localStorage.setItem("nq-theme", theme);

    const supabase = createClient();
    const { data: auth } = await supabase.auth.getUser();
    if (auth.user) {
      await supabase
        .from("user_preferences")
        .upsert({ user_id: auth.user.id, theme, updated_at: new Date().toISOString() }, { onConflict: "user_id" });
    }
  },

  toggle: async () => {
    const next = get().theme === "light" ? "dark" : "light";
    await get().setTheme(next);
  },
}));
