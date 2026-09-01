"use client";

import { create } from "zustand";
import { createClient } from "@/lib/supabase/client";
import type {
  SubjectRow,
  SyllabusChapter,
  SyllabusUnit,
  UserSyllabusProgress,
} from "@/types/database";

interface SyllabusState {
  loading: boolean;
  subjects: SubjectRow[];
  units: SyllabusUnit[];
  chapters: SyllabusChapter[];
  progress: UserSyllabusProgress[];

  fetchAll: () => Promise<void>;
  toggleChapter: (chapterId: string) => Promise<void>;

  chaptersForUnit: (unitId: string) => SyllabusChapter[];
  unitsForSubject: (subjectId: string) => SyllabusUnit[];
  isChapterComplete: (chapterId: string) => boolean;
  subjectPercent: (subjectId: string) => number;
  totalPercent: () => number;
}

export const useSyllabusStore = create<SyllabusState>((set, get) => ({
  loading: true,
  subjects: [],
  units: [],
  chapters: [],
  progress: [],

  fetchAll: async () => {
    set({ loading: true });
    const supabase = createClient();
    const [{ data: subjects }, { data: units }, { data: chapters }, { data: progress }] =
      await Promise.all([
        supabase.from("subjects").select("*").order("order_index"),
        supabase.from("syllabus_units").select("*").order("order_index"),
        supabase.from("syllabus_chapters").select("*").order("order_index"),
        supabase.from("user_syllabus_progress").select("*"),
      ]);

    set({
      subjects: (subjects as SubjectRow[]) ?? [],
      units: (units as SyllabusUnit[]) ?? [],
      chapters: (chapters as SyllabusChapter[]) ?? [],
      progress: (progress as UserSyllabusProgress[]) ?? [],
      loading: false,
    });
  },

  toggleChapter: async (chapterId) => {
    const supabase = createClient();
    const { data: auth } = await supabase.auth.getUser();
    if (!auth.user) return;

    const existing = get().progress.find((p) => p.chapter_id === chapterId);
    const nowComplete = !(existing?.status === "Completed");
    const status: "Completed" | "Not Started" = nowComplete ? "Completed" : "Not Started";
    const completed_at = nowComplete ? new Date().toISOString() : null;

    const nextProgress = existing
      ? get().progress.map((p) => (p.chapter_id === chapterId ? { ...p, status, completed_at } : p))
      : [
          ...get().progress,
          { id: crypto.randomUUID(), user_id: auth.user.id, chapter_id: chapterId, status, completed_at } as UserSyllabusProgress,
        ];
    set({ progress: nextProgress });

    await supabase
      .from("user_syllabus_progress")
      .upsert(
        { user_id: auth.user.id, chapter_id: chapterId, status, completed_at },
        { onConflict: "user_id,chapter_id" }
      );
  },

  chaptersForUnit: (unitId) => get().chapters.filter((c) => c.unit_id === unitId),
  unitsForSubject: (subjectId) => get().units.filter((u) => u.subject_id === subjectId),
  isChapterComplete: (chapterId) =>
    get().progress.some((p) => p.chapter_id === chapterId && p.status === "Completed"),

  subjectPercent: (subjectId) => {
    const unitIds = get().units.filter((u) => u.subject_id === subjectId).map((u) => u.id);
    const chapters = get().chapters.filter((c) => unitIds.includes(c.unit_id));
    if (!chapters.length) return 0;
    const done = chapters.filter((c) => get().isChapterComplete(c.id)).length;
    return Math.round((done / chapters.length) * 100);
  },

  totalPercent: () => {
    const { chapters } = get();
    if (!chapters.length) return 0;
    const done = chapters.filter((c) => get().isChapterComplete(c.id)).length;
    return Math.round((done / chapters.length) * 100);
  },
}));
