"use client";

import { useSessionStore } from "@/store/session-store";
import { useStudyStore } from "@/store/study-store";
import { useSyllabusStore } from "@/store/syllabus-store";

/** Drops every per-user cache. Called on sign-out and when a different user signs in. */
export function resetAllStores() {
  useSessionStore.getState().reset();
  useStudyStore.getState().reset();
  useSyllabusStore.getState().reset();
}
