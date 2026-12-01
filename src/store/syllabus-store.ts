"use client";

import { create } from "zustand";
import { createClient } from "@/lib/supabase/client";
import { fetchAllRows } from "@/lib/supabase/fetch-all";
import { useSessionStore } from "@/store/session-store";
import type {
  SubjectRow,
  SyllabusChapter,
  SyllabusUnit,
  UserSyllabusProgress,
} from "@/types/database";

interface SyllabusState {
  loading: boolean;
  loaded: boolean;
  fetchedAt: number;
  error: string | null;

  subjects: SubjectRow[];
  units: SyllabusUnit[];
  chapters: SyllabusChapter[];
  progress: UserSyllabusProgress[];

  // Indexes derived once per change, so rows don't re-scan the whole syllabus on every render.
  chaptersByUnit: Record<string, SyllabusChapter[]>;
  completedIds: Set<string>;

  fetchAll: (options?: { force?: boolean }) => Promise<void>;
  toggleChapter: (chapterId: string) => Promise<void>;
  reset: () => void;

  chaptersForUnit: (unitId: string) => SyllabusChapter[];
  unitsForSubject: (subjectId: string) => SyllabusUnit[];
  isChapterComplete: (chapterId: string) => boolean;
  subjectPercent: (subjectId: string) => number;
  totalPercent: () => number;
}

const NO_CHAPTERS: SyllabusChapter[] = [];

function groupByUnit(chapters: SyllabusChapter[]) {
  const byUnit: Record<string, SyllabusChapter[]> = {};
  for (const chapter of chapters) {
    (byUnit[chapter.unit_id] ??= []).push(chapter);
  }
  return byUnit;
}

function completedSet(progress: UserSyllabusProgress[]) {
  const ids = new Set<string>();
  for (const p of progress) {
    if (p.status === "Completed") ids.add(p.chapter_id);
  }
  return ids;
}

const emptyData = {
  subjects: [] as SubjectRow[],
  units: [] as SyllabusUnit[],
  chapters: [] as SyllabusChapter[],
  progress: [] as UserSyllabusProgress[],
  chaptersByUnit: {} as Record<string, SyllabusChapter[]>,
  completedIds: new Set<string>(),
};

let inflight: Promise<void> | null = null;
let generation = 0;

export const useSyllabusStore = create<SyllabusState>((set, get) => ({
  loading: true,
  loaded: false,
  fetchedAt: 0,
  error: null,
  ...emptyData,

  fetchAll: (options) => {
    if (get().loaded && !options?.force) return Promise.resolve();
    if (inflight) return inflight;

    // Only show the skeleton on the first load; refreshes keep the current data on screen.
    if (!get().loaded) set({ loading: true, error: null });

    const startedAt = generation;
    inflight = (async () => {
      try {
        const supabase = createClient();
        const [subjects, units, chapters, progress] = await Promise.all([
          fetchAllRows<SubjectRow>((from, to) =>
            supabase.from("subjects").select("*").order("order_index").range(from, to)
          ),
          fetchAllRows<SyllabusUnit>((from, to) =>
            supabase.from("syllabus_units").select("*").order("order_index").order("id").range(from, to)
          ),
          fetchAllRows<SyllabusChapter>((from, to) =>
            supabase.from("syllabus_chapters").select("*").order("order_index").order("id").range(from, to)
          ),
          fetchAllRows<UserSyllabusProgress>((from, to) =>
            supabase.from("user_syllabus_progress").select("*").order("id").range(from, to)
          ),
        ]);

        if (startedAt !== generation) return;
        set({
          subjects,
          units,
          chapters,
          progress,
          chaptersByUnit: groupByUnit(chapters),
          completedIds: completedSet(progress),
          loading: false,
          loaded: true,
          fetchedAt: Date.now(),
          error: null,
        });
      } catch (err) {
        if (startedAt !== generation) return;
        // A failed background refresh keeps whatever is already on screen.
        if (get().loaded) return;
        set({
          loading: false,
          error: err instanceof Error ? err.message : "Could not load the syllabus.",
        });
      } finally {
        if (startedAt === generation) inflight = null;
      }
    })();

    return inflight;
  },

  toggleChapter: async (chapterId) => {
    const userId = await useSessionStore.getState().load();
    if (!userId) return;

    const existing = get().progress.find((p) => p.chapter_id === chapterId);
    const nowComplete = !(existing?.status === "Completed");
    const status: "Completed" | "Not Started" = nowComplete ? "Completed" : "Not Started";
    const completed_at = nowComplete ? new Date().toISOString() : null;

    // optimistic update
    const nextProgress = existing
      ? get().progress.map((p) => (p.chapter_id === chapterId ? { ...p, status, completed_at } : p))
      : [
          ...get().progress,
          { id: crypto.randomUUID(), user_id: userId, chapter_id: chapterId, status, completed_at } as UserSyllabusProgress,
        ];
    set({ progress: nextProgress, completedIds: completedSet(nextProgress) });

    const supabase = createClient();
    const { error } = await supabase
      .from("user_syllabus_progress")
      .upsert(
        { user_id: userId, chapter_id: chapterId, status, completed_at },
        { onConflict: "user_id,chapter_id" }
      );

    if (error) {
      // The write did not land — put this one topic back the way it was.
      const reverted = existing
        ? get().progress.map((p) => (p.chapter_id === chapterId ? existing : p))
        : get().progress.filter((p) => p.chapter_id !== chapterId);
      set({ progress: reverted, completedIds: completedSet(reverted) });
    }
  },

  reset: () => {
    generation += 1;
    inflight = null;
    set({ loading: true, loaded: false, fetchedAt: 0, error: null, ...emptyData, completedIds: new Set<string>() });
  },

  chaptersForUnit: (unitId) => get().chaptersByUnit[unitId] ?? NO_CHAPTERS,
  unitsForSubject: (subjectId) => get().units.filter((u) => u.subject_id === subjectId),
  isChapterComplete: (chapterId) => get().completedIds.has(chapterId),

  subjectPercent: (subjectId) => {
    const { units, chaptersByUnit, completedIds } = get();
    let total = 0;
    let done = 0;
    for (const unit of units) {
      if (unit.subject_id !== subjectId) continue;
      for (const chapter of chaptersByUnit[unit.id] ?? NO_CHAPTERS) {
        total += 1;
        if (completedIds.has(chapter.id)) done += 1;
      }
    }
    return total ? Math.round((done / total) * 100) : 0;
  },

  totalPercent: () => {
    const { chapters, completedIds } = get();
    if (!chapters.length) return 0;
    let done = 0;
    for (const chapter of chapters) {
      if (completedIds.has(chapter.id)) done += 1;
    }
    return Math.round((done / chapters.length) * 100);
  },
}));
