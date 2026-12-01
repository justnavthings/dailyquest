"use client";

import { create } from "zustand";
import { createClient } from "@/lib/supabase/client";
import type {
  DailyLog,
  Priority,
  StudyDay,
  Subject,
  Subtask,
  Task,
  TaskStatus,
  TaskType,
} from "@/types/database";

interface StudyState {
  loading: boolean;
  loaded: boolean;
  fetchedAt: number;
  error: string | null;
  days: StudyDay[];
  tasks: Task[];
  subtasks: Subtask[];
  logs: DailyLog[];
  activeDayId: string | null;

  fetchAll: (options?: { force?: boolean }) => Promise<void>;
  reset: () => void;
  createNextDay: (title?: string) => Promise<StudyDay | null>;
  setActiveDay: (id: string) => void;

  addTask: (input: {
    study_day_id: string;
    title: string;
    subject: Subject;
    priority: Priority;
    task_type: TaskType;
    syllabus_unit_id?: string | null;
    syllabus_chapter_id?: string | null;
  }) => Promise<void>;
  toggleTask: (taskId: string) => Promise<void>;
  setTaskStatus: (taskId: string, status: TaskStatus) => Promise<void>;
  deleteTask: (taskId: string) => Promise<void>;

  addSubtask: (taskId: string, title: string) => Promise<void>;
  toggleSubtask: (subtaskId: string) => Promise<void>;

  addLog: (input: { study_day_id: string; description: string; subject?: Subject; duration_minutes?: number }) => Promise<void>;

  // derived
  dayProgress: (dayId: string) => number;
  overallProgress: () => number;
  subjectProgress: (subject: Subject) => number;
  currentStreak: () => number;
}

let inflight: Promise<void> | null = null;
let generation = 0;

export const useStudyStore = create<StudyState>((set, get) => ({
  loading: true,
  loaded: false,
  fetchedAt: 0,
  error: null,
  days: [],
  tasks: [],
  subtasks: [],
  logs: [],
  activeDayId: null,

  fetchAll: (options) => {
    if (get().loaded && !options?.force) return Promise.resolve();
    if (inflight) return inflight;

    // Only show the skeleton on the first load; refreshes keep the current data on screen.
    if (!get().loaded) set({ loading: true, error: null });

    const startedAt = generation;
    inflight = (async () => {
      try {
        const supabase = createClient();
        const [daysRes, tasksRes, logsRes] = await Promise.all([
          supabase.from("study_days").select("*").order("day_number", { ascending: true }),
          supabase.from("tasks").select("*").order("created_at", { ascending: true }),
          supabase.from("daily_logs").select("*").order("created_at", { ascending: false }),
        ]);
        const failed = daysRes.error ?? tasksRes.error ?? logsRes.error;
        if (failed) throw new Error(failed.message);

        const tasks = (tasksRes.data as Task[]) ?? [];
        let subtasks: Subtask[] = [];
        if (tasks.length) {
          const { data, error } = await supabase
            .from("subtasks")
            .select("*")
            .in("task_id", tasks.map((t) => t.id))
            .order("order_index", { ascending: true })
            .order("created_at", { ascending: true });
          if (error) throw new Error(error.message);
          subtasks = (data as Subtask[]) ?? [];
        }

        if (startedAt !== generation) return;

        const dayList = (daysRes.data as StudyDay[]) ?? [];
        const latest = dayList[dayList.length - 1];
        const currentActive = get().activeDayId;

        set({
          days: dayList,
          tasks,
          subtasks,
          logs: (logsRes.data as DailyLog[]) ?? [],
          // keep the day the user is looking at when this is a background refresh
          activeDayId:
            currentActive && dayList.some((d) => d.id === currentActive)
              ? currentActive
              : latest
                ? latest.id
                : null,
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
          error: err instanceof Error ? err.message : "Could not load your study data.",
        });
      } finally {
        if (startedAt === generation) inflight = null;
      }
    })();

    return inflight;
  },

  reset: () => {
    generation += 1;
    inflight = null;
    set({
      loading: true,
      loaded: false,
      fetchedAt: 0,
      error: null,
      days: [],
      tasks: [],
      subtasks: [],
      logs: [],
      activeDayId: null,
    });
  },

  setActiveDay: (id) => set({ activeDayId: id }),

  createNextDay: async (title) => {
    const supabase = createClient();
    const { data: auth } = await supabase.auth.getUser();
    if (!auth.user) return null;

    const lastNumber = get().days.reduce((max, d) => Math.max(max, d.day_number), 0);
    const { data, error } = await supabase
      .from("study_days")
      .insert({ user_id: auth.user.id, day_number: lastNumber + 1, title: title ?? null })
      .select()
      .single();

    if (error || !data) return null;
    const day = data as StudyDay;
    set({ days: [...get().days, day], activeDayId: day.id });
    return day;
  },

  addTask: async (input) => {
    const supabase = createClient();
    const { data: auth } = await supabase.auth.getUser();
    if (!auth.user) return;

    const { data, error } = await supabase
      .from("tasks")
      .insert({
        user_id: auth.user.id,
        study_day_id: input.study_day_id,
        title: input.title,
        subject: input.subject,
        priority: input.priority,
        task_type: input.task_type,
        syllabus_unit_id: input.syllabus_unit_id ?? null,
        syllabus_chapter_id: input.syllabus_chapter_id ?? null,
      })
      .select()
      .single();

    if (!error && data) {
      set({ tasks: [...get().tasks, data as Task] });
    }
  },

  toggleTask: async (taskId) => {
    const supabase = createClient();
    const task = get().tasks.find((t) => t.id === taskId);
    if (!task) return;
    const nextCompleted = !task.is_completed;
    const nextStatus: TaskStatus = nextCompleted ? "Completed" : "Not Started";

    // optimistic update
    set({
      tasks: get().tasks.map((t) =>
        t.id === taskId ? { ...t, is_completed: nextCompleted, status: nextStatus } : t
      ),
    });

    await supabase.from("tasks").update({ is_completed: nextCompleted, status: nextStatus }).eq("id", taskId);
  },

  setTaskStatus: async (taskId, status) => {
    const supabase = createClient();
    const is_completed = status === "Completed";
    set({
      tasks: get().tasks.map((t) => (t.id === taskId ? { ...t, status, is_completed } : t)),
    });
    await supabase.from("tasks").update({ status, is_completed }).eq("id", taskId);
  },

  deleteTask: async (taskId) => {
    const supabase = createClient();
    set({
      tasks: get().tasks.filter((t) => t.id !== taskId),
      subtasks: get().subtasks.filter((s) => s.task_id !== taskId),
    });
    await supabase.from("tasks").delete().eq("id", taskId);
  },

  addSubtask: async (taskId, title) => {
    const supabase = createClient();
    const { data: auth } = await supabase.auth.getUser();
    if (!auth.user) return;

    const { data, error } = await supabase
      .from("subtasks")
      .insert({ task_id: taskId, user_id: auth.user.id, title })
      .select()
      .single();

    if (!error && data) {
      set({ subtasks: [...get().subtasks, data as Subtask] });
    }
  },

  toggleSubtask: async (subtaskId) => {
    const supabase = createClient();
    const subtask = get().subtasks.find((s) => s.id === subtaskId);
    if (!subtask) return;
    const nextCompleted = !subtask.is_completed;

    const updatedSubtasks = get().subtasks.map((s) =>
      s.id === subtaskId ? { ...s, is_completed: nextCompleted } : s
    );
    set({ subtasks: updatedSubtasks });
    await supabase.from("subtasks").update({ is_completed: nextCompleted }).eq("id", subtaskId);

    // auto-complete parent task when every subtask is done
    const siblings = updatedSubtasks.filter((s) => s.task_id === subtask.task_id);
    const allDone = siblings.length > 0 && siblings.every((s) => s.is_completed);
    const task = get().tasks.find((t) => t.id === subtask.task_id);
    if (task && allDone && !task.is_completed) {
      await get().toggleTask(task.id);
    }
  },

  addLog: async (input) => {
    const supabase = createClient();
    const { data: auth } = await supabase.auth.getUser();
    if (!auth.user) return;

    const { data, error } = await supabase
      .from("daily_logs")
      .insert({
        user_id: auth.user.id,
        study_day_id: input.study_day_id,
        description: input.description,
        subject: input.subject ?? null,
        duration_minutes: input.duration_minutes ?? null,
      })
      .select()
      .single();

    if (!error && data) {
      set({ logs: [data as DailyLog, ...get().logs] });
    }
  },

  dayProgress: (dayId) => {
    const tasks = get().tasks.filter((t) => t.study_day_id === dayId);
    if (!tasks.length) return 0;
    return Math.round((tasks.filter((t) => t.is_completed).length / tasks.length) * 100);
  },

  overallProgress: () => {
    const { tasks } = get();
    if (!tasks.length) return 0;
    return Math.round((tasks.filter((t) => t.is_completed).length / tasks.length) * 100);
  },

  subjectProgress: (subject) => {
    const tasks = get().tasks.filter((t) => t.subject === subject);
    if (!tasks.length) return 0;
    return Math.round((tasks.filter((t) => t.is_completed).length / tasks.length) * 100);
  },

  currentStreak: () => {
    const { days, tasks, logs } = get();
    const sorted = [...days].sort((a, b) => b.day_number - a.day_number);
    let streak = 0;
    for (const day of sorted) {
      const dayTasks = tasks.filter((t) => t.study_day_id === day.id);
      const hasCompletion = dayTasks.some((t) => t.is_completed);
      const hasLog = logs.some((l) => l.study_day_id === day.id);
      if (hasCompletion || hasLog) {
        streak += 1;
      } else {
        break;
      }
    }
    return streak;
  },
}));
