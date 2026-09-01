-- ============================================================
-- DAILY QUEST — core schema
-- Run this in the Supabase SQL editor (or via `supabase db push`)
-- ============================================================

create extension if not exists "pgcrypto";

-- ---------- profiles ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  created_at timestamptz not null default now()
);

-- ---------- study_days ----------
create table if not exists public.study_days (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  day_number int not null,
  date date not null default current_date,
  title text,
  notes text,
  created_at timestamptz not null default now(),
  unique (user_id, day_number)
);

-- ---------- subjects / syllabus_units / syllabus_chapters (global, shared) ----------
create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  order_index int not null
);

create table if not exists public.syllabus_units (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  name text not null,
  order_index int not null
);

create table if not exists public.syllabus_chapters (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid not null references public.syllabus_units(id) on delete cascade,
  name text not null,
  detail text,
  order_index int not null
);

-- ---------- tasks ----------
create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  study_day_id uuid not null references public.study_days(id) on delete cascade,
  title text not null,
  subject text not null default 'Other' check (subject in ('Physics','Chemistry','Biology','Other')),
  syllabus_unit_id uuid references public.syllabus_units(id) on delete set null,
  syllabus_chapter_id uuid references public.syllabus_chapters(id) on delete set null,
  priority text not null default 'Medium' check (priority in ('Low','Medium','High')),
  status text not null default 'Not Started' check (status in ('Not Started','In Progress','Partially Completed','Completed')),
  task_type text not null default 'Study' check (task_type in ('Study','Revision','Practice Questions','Mock Test','Other')),
  is_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- subtasks ----------
create table if not exists public.subtasks (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  is_completed boolean not null default false,
  order_index int not null default 0,
  created_at timestamptz not null default now()
);

-- ---------- daily_logs ----------
create table if not exists public.daily_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  study_day_id uuid not null references public.study_days(id) on delete cascade,
  description text not null,
  subject text check (subject in ('Physics','Chemistry','Biology','Other')),
  duration_minutes int,
  created_at timestamptz not null default now()
);

-- ---------- user_syllabus_progress ----------
create table if not exists public.user_syllabus_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  chapter_id uuid not null references public.syllabus_chapters(id) on delete cascade,
  status text not null default 'Not Started' check (status in ('Not Started','In Progress','Completed')),
  completed_at timestamptz,
  unique (user_id, chapter_id)
);

-- ---------- user_preferences ----------
create table if not exists public.user_preferences (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  theme text not null default 'light' check (theme in ('light','dark')),
  updated_at timestamptz not null default now()
);

-- indexes
create index if not exists idx_study_days_user on public.study_days(user_id);
create index if not exists idx_tasks_user on public.tasks(user_id);
create index if not exists idx_tasks_day on public.tasks(study_day_id);
create index if not exists idx_subtasks_task on public.subtasks(task_id);
create index if not exists idx_logs_user on public.daily_logs(user_id);
create index if not exists idx_progress_user on public.user_syllabus_progress(user_id);
create index if not exists idx_chapters_unit on public.syllabus_chapters(unit_id);
create index if not exists idx_units_subject on public.syllabus_units(subject_id);

-- ---------- auto-create profile + preferences on signup ----------
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, display_name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1)));
  insert into public.user_preferences (user_id, theme) values (new.id, 'light');
  return new;
end;
$$ language plpgsql security definer set search_path = public;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- keep tasks.updated_at fresh
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists tasks_set_updated_at on public.tasks;
create trigger tasks_set_updated_at
  before update on public.tasks
  for each row execute procedure public.set_updated_at();

-- ============================================================
-- Row Level Security
-- ============================================================
alter table public.profiles enable row level security;
alter table public.study_days enable row level security;
alter table public.tasks enable row level security;
alter table public.subtasks enable row level security;
alter table public.daily_logs enable row level security;
alter table public.user_syllabus_progress enable row level security;
alter table public.user_preferences enable row level security;
alter table public.subjects enable row level security;
alter table public.syllabus_units enable row level security;
alter table public.syllabus_chapters enable row level security;

-- subjects/units/chapters: readable by any authenticated user, no writes from client
create policy "syllabus readable by authenticated" on public.subjects
  for select using (auth.role() = 'authenticated');
create policy "units readable by authenticated" on public.syllabus_units
  for select using (auth.role() = 'authenticated');
create policy "chapters readable by authenticated" on public.syllabus_chapters
  for select using (auth.role() = 'authenticated');

-- profiles: user can read/update only their own row
create policy "profiles select own" on public.profiles for select using (auth.uid() = id);
create policy "profiles update own" on public.profiles for update using (auth.uid() = id);

-- generic "owns user_id" policy pattern for the rest
create policy "study_days all own" on public.study_days
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "tasks all own" on public.tasks
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "subtasks all own" on public.subtasks
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "daily_logs all own" on public.daily_logs
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "progress all own" on public.user_syllabus_progress
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "preferences all own" on public.user_preferences
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
