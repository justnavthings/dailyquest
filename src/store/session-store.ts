"use client";

import { create } from "zustand";
import { createClient } from "@/lib/supabase/client";
import type { Profile } from "@/types/database";

interface SessionState {
  ready: boolean;
  userId: string | null;
  profile: Profile | null;

  /** Resolves the signed-in user + profile once, then serves it from memory. */
  load: () => Promise<string | null>;
  setProfile: (profile: Profile) => void;
  reset: () => void;
}

let inflight: Promise<string | null> | null = null;
let generation = 0;

export const useSessionStore = create<SessionState>((set, get) => ({
  ready: false,
  userId: null,
  profile: null,

  load: () => {
    if (get().ready) return Promise.resolve(get().userId);
    if (inflight) return inflight;

    const startedAt = generation;
    inflight = (async () => {
      try {
        const supabase = createClient();
        const { data: auth } = await supabase.auth.getUser();
        const userId = auth.user?.id ?? null;

        let profile: Profile | null = null;
        if (userId) {
          const { data } = await supabase
            .from("profiles")
            .select("*")
            .eq("id", userId)
            .maybeSingle();
          profile = (data as Profile) ?? null;
        }

        // Ignore the result if the session was reset (sign-out) while this was in flight.
        if (startedAt === generation) set({ ready: true, userId, profile });
        return userId;
      } finally {
        if (startedAt === generation) inflight = null;
      }
    })();

    return inflight;
  },

  setProfile: (profile) => set({ profile }),

  reset: () => {
    generation += 1;
    inflight = null;
    set({ ready: false, userId: null, profile: null });
  },
}));
