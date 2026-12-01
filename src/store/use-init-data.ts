"use client";

import { useCallback, useEffect } from "react";

import { useSessionStore } from "@/store/session-store";
import { useStudyStore } from "@/store/study-store";
import { useSyllabusStore } from "@/store/syllabus-store";

/** Cached data older than this is refreshed in the background when a page mounts. */
const STALE_AFTER_MS = 5 * 60 * 1000;

interface Needs {
  /** Study days, tasks, subtasks and logs. */
  study?: boolean;
  /** Subjects, units, topics and the user's syllabus progress. */
  syllabus?: boolean;
}

/**
 * Loads only what the calling page needs. Each dataset is fetched once per
 * session and then served from the store, so moving between pages is instant
 * instead of re-downloading everything (the syllabus alone is ~770 rows).
 */
export function useInitData({ study = false, syllabus = false }: Needs = {}) {
  const sessionReady = useSessionStore((s) => s.ready);
  const profile = useSessionStore((s) => s.profile);

  const studyLoading = useStudyStore((s) => s.loading);
  const studyError = useStudyStore((s) => s.error);
  const syllabusLoading = useSyllabusStore((s) => s.loading);
  const syllabusError = useSyllabusStore((s) => s.error);

  useEffect(() => {
    void useSessionStore.getState().load();

    if (study) {
      const { loaded, fetchedAt, fetchAll } = useStudyStore.getState();
      void fetchAll({ force: loaded && Date.now() - fetchedAt > STALE_AFTER_MS });
    }
    if (syllabus) {
      const { loaded, fetchedAt, fetchAll } = useSyllabusStore.getState();
      void fetchAll({ force: loaded && Date.now() - fetchedAt > STALE_AFTER_MS });
    }
  }, [study, syllabus]);

  const retry = useCallback(() => {
    if (study) void useStudyStore.getState().fetchAll({ force: true });
    if (syllabus) void useSyllabusStore.getState().fetchAll({ force: true });
  }, [study, syllabus]);

  return {
    profile,
    loading: !sessionReady || (study && studyLoading) || (syllabus && syllabusLoading),
    error: (study ? studyError : null) ?? (syllabus ? syllabusError : null),
    retry,
  };
}
