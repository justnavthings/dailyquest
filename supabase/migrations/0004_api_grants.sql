-- ============================================================
-- DAILY QUEST — explicit API grants
-- Newer Supabase projects may not expose new public tables to the API roles
-- automatically. Row Level Security still decides which rows are visible.
-- Safe to re-run.
-- ============================================================

grant usage on schema public to authenticated;

grant select on public.subjects, public.syllabus_units, public.syllabus_chapters to authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, update, delete on
  public.study_days, public.tasks, public.subtasks, public.daily_logs,
  public.user_syllabus_progress, public.user_preferences
  to authenticated;

-- Only the signup trigger should run this function, never an API call.
revoke execute on function public.handle_new_user() from public, anon, authenticated;
