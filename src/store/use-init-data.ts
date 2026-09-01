"use client";

import { useEffect, useState } from "react";
import { createClient } from "@/lib/supabase/client";
import { useStudyStore } from "@/store/study-store";
import { useSyllabusStore } from "@/store/syllabus-store";
import type { Profile } from "@/types/database";

export function useInitData() {
  const [profile, setProfile] = useState<Profile | null>(null);
  const fetchStudy = useStudyStore((s) => s.fetchAll);
  const fetchSyllabus = useSyllabusStore((s) => s.fetchAll);
  const studyLoading = useStudyStore((s) => s.loading);
  const syllabusLoading = useSyllabusStore((s) => s.loading);

  useEffect(() => {
    const supabase = createClient();
    (async () => {
      const { data: auth } = await supabase.auth.getUser();
      if (auth.user) {
        const { data } = await supabase.from("profiles").select("*").eq("id", auth.user.id).maybeSingle();
        setProfile((data as unknown as Profile) ?? null);
      }
      fetchStudy();
      fetchSyllabus();
    })();
  }, [fetchStudy, fetchSyllabus]);

  return { profile, loading: studyLoading || syllabusLoading };
}
