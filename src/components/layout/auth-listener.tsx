"use client";

import { useEffect } from "react";
import { createClient } from "@/lib/supabase/client";
import { resetAllStores } from "@/store/reset";
import { useSessionStore } from "@/store/session-store";

/**
 * Data is cached in memory for the whole session, so it has to be thrown away
 * when the session ends or a different account signs in on the same tab.
 */
export function AuthListener() {
  useEffect(() => {
    const supabase = createClient();
    const { data } = supabase.auth.onAuthStateChange((event, session) => {
      const cachedUserId = useSessionStore.getState().userId;
      const nextUserId = session?.user?.id ?? null;

      if (event === "SIGNED_OUT" || (cachedUserId && nextUserId && cachedUserId !== nextUserId)) {
        resetAllStores();
      }
    });
    return () => data.subscription.unsubscribe();
  }, []);

  return null;
}
