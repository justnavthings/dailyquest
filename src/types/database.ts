export type Subject = "Physics" | "Chemistry" | "Biology" | "Other";
export type Priority = "Low" | "Medium" | "High";
export type TaskStatus = "Not Started" | "In Progress" | "Partially Completed" | "Completed";
export type TaskType = "Study" | "Revision" | "Practice Questions" | "Mock Test" | "Other";
export type ProgressStatus = "Not Started" | "In Progress" | "Completed";
export type Theme = "light" | "dark";

export interface Profile {
  id: string;
  email: string | null;
  display_name: string | null;
  created_at: string;
}

export interface StudyDay {
  id: string;
  user_id: string;
  day_number: number;
  date: string;
  title: string | null;
  notes: string | null;
  created_at: string;
}

export interface Task {
  id: string;
  user_id: string;
  study_day_id: string;
  title: string;
  subject: Subject;
  syllabus_unit_id: string | null;
  syllabus_chapter_id: string | null;
  priority: Priority;
  status: TaskStatus;
  task_type: TaskType;
  is_completed: boolean;
  created_at: string;
  updated_at: string;
}

export interface Subtask {
  id: string;
  task_id: string;
  user_id: string;
  title: string;
  is_completed: boolean;
  order_index: number;
  created_at: string;
}

export interface DailyLog {
  id: string;
  user_id: string;
  study_day_id: string;
  description: string;
  subject: Subject | null;
  duration_minutes: number | null;
  created_at: string;
}

export interface SubjectRow {
  id: string;
  name: string;
  order_index: number;
}

export interface SyllabusUnit {
  id: string;
  subject_id: string;
  name: string;
  order_index: number;
}

export interface SyllabusChapter {
  id: string;
  unit_id: string;
  name: string;
  detail: string | null;
  order_index: number;
}

export interface UserSyllabusProgress {
  id: string;
  user_id: string;
  chapter_id: string;
  status: ProgressStatus;
  completed_at: string | null;
}

export interface UserPreferences {
  id: string;
  user_id: string;
  theme: Theme;
  updated_at: string;
}

// Minimal Database type so @supabase/ssr generics are satisfied.
// Extend with `supabase gen types typescript` once your project is live for full inference.
export type Database = Record<string, unknown>;
