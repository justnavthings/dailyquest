-- One-paste setup for a brand-new Supabase project (0001 + 0003 + 0004).
-- Run once, in an EMPTY project. Not for an existing Daily Quest database.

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

-- ============================================================
-- DAILY QUEST — detailed syllabus (topic-level rows)
-- GENERATED by supabase/generate-syllabus-migration.mjs — do not edit by hand.
-- Source: NMC / UGMEB public notice No. U-14023/19/2023-UGMEB dated 14-12-2024 — Syllabus for NEET (UG) 2025
--
--   Physics   20 units, 270 topics
--   Chemistry 20 units, 264 topics
--   Biology   10 units, 238 topics
--   Total     772 topics
--
-- Replaces the one-paragraph-per-unit rows from 0002 with one row per topic.
--   * Units are kept (matched by subject + order), so task links survive.
--   * Topics are matched by name inside their unit, so re-running is a no-op
--     and never clears progress on topics that still exist.
--   * If you had ticked every existing row of a unit, all of that unit's
--     topics are marked completed for you.
-- ============================================================

do $migration$
declare
  v_data jsonb := $syllabus$[
 {
  "subject": "Physics",
  "unit_order": 1,
  "unit_name": "Unit 1: PHYSICS AND MEASUREMENT",
  "topics": [
   {
    "name": "Units of measurements",
    "detail": null
   },
   {
    "name": "System of units; SI units",
    "detail": null
   },
   {
    "name": "Fundamental and derived units",
    "detail": null
   },
   {
    "name": "Least count",
    "detail": null
   },
   {
    "name": "Significant figures",
    "detail": null
   },
   {
    "name": "Errors in measurements",
    "detail": null
   },
   {
    "name": "Dimensions of physical quantities",
    "detail": null
   },
   {
    "name": "Dimensional analysis and its applications",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 2,
  "unit_name": "Unit 2: KINEMATICS",
  "topics": [
   {
    "name": "Frame of reference",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Motion in a straight line",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Position–time graph",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Speed and velocity",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Uniform and non-uniform motion",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Average speed and instantaneous velocity",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Uniformly accelerated motion",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Velocity–time and position–time graphs",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Relations for uniformly accelerated motion",
    "detail": "Motion in a straight line"
   },
   {
    "name": "Scalars and vectors",
    "detail": "Vectors"
   },
   {
    "name": "Vector addition and subtraction",
    "detail": "Vectors"
   },
   {
    "name": "Scalar and vector products",
    "detail": "Vectors"
   },
   {
    "name": "Unit vector",
    "detail": "Vectors"
   },
   {
    "name": "Resolution of a vector",
    "detail": "Vectors"
   },
   {
    "name": "Relative velocity",
    "detail": "Motion in a plane"
   },
   {
    "name": "Motion in a plane",
    "detail": "Motion in a plane"
   },
   {
    "name": "Projectile motion",
    "detail": "Motion in a plane"
   },
   {
    "name": "Uniform circular motion",
    "detail": "Motion in a plane"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 3,
  "unit_name": "Unit 3: LAWS OF MOTION",
  "topics": [
   {
    "name": "Force and inertia",
    "detail": "Newton's laws"
   },
   {
    "name": "Newton's first law of motion",
    "detail": "Newton's laws"
   },
   {
    "name": "Momentum",
    "detail": "Newton's laws"
   },
   {
    "name": "Newton's second law of motion",
    "detail": "Newton's laws"
   },
   {
    "name": "Impulse",
    "detail": "Newton's laws"
   },
   {
    "name": "Newton's third law of motion",
    "detail": "Newton's laws"
   },
   {
    "name": "Law of conservation of linear momentum and its applications",
    "detail": "Newton's laws"
   },
   {
    "name": "Equilibrium of concurrent forces",
    "detail": "Newton's laws"
   },
   {
    "name": "Static and kinetic friction",
    "detail": "Friction"
   },
   {
    "name": "Laws of friction",
    "detail": "Friction"
   },
   {
    "name": "Rolling friction",
    "detail": "Friction"
   },
   {
    "name": "Dynamics of uniform circular motion: centripetal force and its applications",
    "detail": "Dynamics of uniform circular motion"
   },
   {
    "name": "Vehicle on a level circular road",
    "detail": "Dynamics of uniform circular motion"
   },
   {
    "name": "Vehicle on a banked road",
    "detail": "Dynamics of uniform circular motion"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 4,
  "unit_name": "Unit 4: WORK, ENERGY, AND POWER",
  "topics": [
   {
    "name": "Work done by a constant force",
    "detail": null
   },
   {
    "name": "Work done by a variable force",
    "detail": null
   },
   {
    "name": "Kinetic and potential energies",
    "detail": null
   },
   {
    "name": "Work–energy theorem",
    "detail": null
   },
   {
    "name": "Power",
    "detail": null
   },
   {
    "name": "Potential energy of a spring",
    "detail": null
   },
   {
    "name": "Conservation of mechanical energy",
    "detail": null
   },
   {
    "name": "Conservative and non-conservative forces",
    "detail": null
   },
   {
    "name": "Motion in a vertical circle",
    "detail": null
   },
   {
    "name": "Elastic and inelastic collisions in one dimension",
    "detail": null
   },
   {
    "name": "Elastic and inelastic collisions in two dimensions",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 5,
  "unit_name": "Unit 5: ROTATIONAL MOTION",
  "topics": [
   {
    "name": "Centre of mass of a two-particle system",
    "detail": null
   },
   {
    "name": "Centre of mass of a rigid body",
    "detail": null
   },
   {
    "name": "Basic concepts of rotational motion",
    "detail": null
   },
   {
    "name": "Moment of a force; torque",
    "detail": null
   },
   {
    "name": "Angular momentum",
    "detail": null
   },
   {
    "name": "Conservation of angular momentum and its applications",
    "detail": null
   },
   {
    "name": "Moment of inertia",
    "detail": null
   },
   {
    "name": "Radius of gyration",
    "detail": null
   },
   {
    "name": "Values of moments of inertia for simple geometrical objects",
    "detail": null
   },
   {
    "name": "Parallel and perpendicular axes theorems and their applications",
    "detail": null
   },
   {
    "name": "Equilibrium of rigid bodies",
    "detail": null
   },
   {
    "name": "Rigid body rotation and equations of rotational motion",
    "detail": null
   },
   {
    "name": "Comparison of linear and rotational motions",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 6,
  "unit_name": "Unit 6: GRAVITATION",
  "topics": [
   {
    "name": "Universal law of gravitation",
    "detail": null
   },
   {
    "name": "Acceleration due to gravity",
    "detail": null
   },
   {
    "name": "Variation of acceleration due to gravity with altitude and depth",
    "detail": null
   },
   {
    "name": "Kepler's laws of planetary motion",
    "detail": null
   },
   {
    "name": "Gravitational potential energy",
    "detail": null
   },
   {
    "name": "Gravitational potential",
    "detail": null
   },
   {
    "name": "Escape velocity",
    "detail": null
   },
   {
    "name": "Motion of a satellite",
    "detail": null
   },
   {
    "name": "Orbital velocity",
    "detail": null
   },
   {
    "name": "Time period and energy of a satellite",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 7,
  "unit_name": "Unit 7: PROPERTIES OF SOLIDS AND LIQUIDS",
  "topics": [
   {
    "name": "Elastic behaviour; stress–strain relationship",
    "detail": "Elasticity"
   },
   {
    "name": "Hooke's law",
    "detail": "Elasticity"
   },
   {
    "name": "Young's modulus",
    "detail": "Elasticity"
   },
   {
    "name": "Bulk modulus",
    "detail": "Elasticity"
   },
   {
    "name": "Modulus of rigidity",
    "detail": "Elasticity"
   },
   {
    "name": "Pressure due to a fluid column",
    "detail": "Fluids"
   },
   {
    "name": "Pascal's law and its applications",
    "detail": "Fluids"
   },
   {
    "name": "Effect of gravity on fluid pressure",
    "detail": "Fluids"
   },
   {
    "name": "Viscosity",
    "detail": "Fluids"
   },
   {
    "name": "Stokes' law; terminal velocity",
    "detail": "Fluids"
   },
   {
    "name": "Streamline and turbulent flow; critical velocity",
    "detail": "Fluids"
   },
   {
    "name": "Bernoulli's principle and its applications",
    "detail": "Fluids"
   },
   {
    "name": "Surface energy and surface tension",
    "detail": "Surface tension"
   },
   {
    "name": "Angle of contact",
    "detail": "Surface tension"
   },
   {
    "name": "Excess of pressure across a curved surface",
    "detail": "Surface tension"
   },
   {
    "name": "Applications of surface tension: drops, bubbles and capillary rise",
    "detail": "Surface tension"
   },
   {
    "name": "Heat, temperature and thermal expansion",
    "detail": "Thermal properties"
   },
   {
    "name": "Specific heat capacity; calorimetry",
    "detail": "Thermal properties"
   },
   {
    "name": "Change of state; latent heat",
    "detail": "Thermal properties"
   },
   {
    "name": "Heat transfer: conduction, convection and radiation",
    "detail": "Thermal properties"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 8,
  "unit_name": "Unit 8: THERMODYNAMICS",
  "topics": [
   {
    "name": "Thermal equilibrium",
    "detail": null
   },
   {
    "name": "Zeroth law of thermodynamics; concept of temperature",
    "detail": null
   },
   {
    "name": "Heat, work and internal energy",
    "detail": null
   },
   {
    "name": "First law of thermodynamics",
    "detail": null
   },
   {
    "name": "Isothermal and adiabatic processes",
    "detail": null
   },
   {
    "name": "Second law of thermodynamics",
    "detail": null
   },
   {
    "name": "Reversible and irreversible processes",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 9,
  "unit_name": "Unit 9: KINETIC THEORY OF GASES",
  "topics": [
   {
    "name": "Equation of state of a perfect gas",
    "detail": null
   },
   {
    "name": "Work done on compressing a gas",
    "detail": null
   },
   {
    "name": "Kinetic theory of gases: assumptions",
    "detail": null
   },
   {
    "name": "Kinetic theory of gases: concept of pressure",
    "detail": null
   },
   {
    "name": "Kinetic interpretation of temperature",
    "detail": null
   },
   {
    "name": "RMS speed of gas molecules",
    "detail": null
   },
   {
    "name": "Degrees of freedom",
    "detail": null
   },
   {
    "name": "Law of equipartition of energy",
    "detail": null
   },
   {
    "name": "Applications to specific heat capacities of gases",
    "detail": null
   },
   {
    "name": "Mean free path",
    "detail": null
   },
   {
    "name": "Avogadro's number",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 10,
  "unit_name": "Unit 10: OSCILLATIONS AND WAVES",
  "topics": [
   {
    "name": "Oscillations and periodic motion: time period, frequency, displacement as a function of time",
    "detail": "Oscillations"
   },
   {
    "name": "Periodic functions",
    "detail": "Oscillations"
   },
   {
    "name": "Simple harmonic motion (S.H.M.) and its equation",
    "detail": "Oscillations"
   },
   {
    "name": "Phase",
    "detail": "Oscillations"
   },
   {
    "name": "Oscillations of a spring: restoring force and force constant",
    "detail": "Oscillations"
   },
   {
    "name": "Energy in S.H.M.: kinetic and potential energies",
    "detail": "Oscillations"
   },
   {
    "name": "Simple pendulum: derivation of expression for its time period",
    "detail": "Oscillations"
   },
   {
    "name": "Wave motion",
    "detail": "Waves"
   },
   {
    "name": "Longitudinal and transverse waves",
    "detail": "Waves"
   },
   {
    "name": "Speed of a travelling wave",
    "detail": "Waves"
   },
   {
    "name": "Displacement relation for a progressive wave",
    "detail": "Waves"
   },
   {
    "name": "Principle of superposition of waves",
    "detail": "Waves"
   },
   {
    "name": "Reflection of waves",
    "detail": "Waves"
   },
   {
    "name": "Standing waves in strings and organ pipes",
    "detail": "Waves"
   },
   {
    "name": "Fundamental mode and harmonics",
    "detail": "Waves"
   },
   {
    "name": "Beats",
    "detail": "Waves"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 11,
  "unit_name": "Unit 11: ELECTROSTATICS",
  "topics": [
   {
    "name": "Electric charges; conservation of charge",
    "detail": "Electric charges"
   },
   {
    "name": "Coulomb's law: forces between two point charges",
    "detail": "Electric charges"
   },
   {
    "name": "Forces between multiple charges: superposition principle",
    "detail": "Electric charges"
   },
   {
    "name": "Continuous charge distribution",
    "detail": "Electric charges"
   },
   {
    "name": "Electric field; electric field due to a point charge",
    "detail": "Electric field"
   },
   {
    "name": "Electric field lines",
    "detail": "Electric field"
   },
   {
    "name": "Electric dipole; electric field due to a dipole",
    "detail": "Electric field"
   },
   {
    "name": "Torque on a dipole in a uniform electric field",
    "detail": "Electric field"
   },
   {
    "name": "Electric flux",
    "detail": "Gauss's law"
   },
   {
    "name": "Gauss's law",
    "detail": "Gauss's law"
   },
   {
    "name": "Gauss's law: field due to an infinitely long uniformly charged straight wire",
    "detail": "Gauss's law"
   },
   {
    "name": "Gauss's law: field due to a uniformly charged infinite plane sheet",
    "detail": "Gauss's law"
   },
   {
    "name": "Gauss's law: field due to a uniformly charged thin spherical shell",
    "detail": "Gauss's law"
   },
   {
    "name": "Electric potential and its calculation for a point charge",
    "detail": "Electric potential"
   },
   {
    "name": "Electric potential for an electric dipole and a system of charges",
    "detail": "Electric potential"
   },
   {
    "name": "Potential difference",
    "detail": "Electric potential"
   },
   {
    "name": "Equipotential surfaces",
    "detail": "Electric potential"
   },
   {
    "name": "Electrical potential energy of a system of two point charges",
    "detail": "Electric potential"
   },
   {
    "name": "Potential energy of an electric dipole in an electrostatic field",
    "detail": "Electric potential"
   },
   {
    "name": "Conductors and insulators",
    "detail": "Capacitance"
   },
   {
    "name": "Dielectrics and electric polarization",
    "detail": "Capacitance"
   },
   {
    "name": "Capacitors and capacitance",
    "detail": "Capacitance"
   },
   {
    "name": "Combination of capacitors in series and parallel",
    "detail": "Capacitance"
   },
   {
    "name": "Capacitance of a parallel plate capacitor with and without dielectric medium between the plates",
    "detail": "Capacitance"
   },
   {
    "name": "Energy stored in a capacitor",
    "detail": "Capacitance"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 12,
  "unit_name": "Unit 12: CURRENT ELECTRICITY",
  "topics": [
   {
    "name": "Electric current",
    "detail": null
   },
   {
    "name": "Drift velocity, mobility and their relation with electric current",
    "detail": null
   },
   {
    "name": "Ohm's law",
    "detail": null
   },
   {
    "name": "Electrical resistance",
    "detail": null
   },
   {
    "name": "V–I characteristics of ohmic and non-ohmic conductors",
    "detail": null
   },
   {
    "name": "Electrical energy and power",
    "detail": null
   },
   {
    "name": "Electrical resistivity and conductivity",
    "detail": null
   },
   {
    "name": "Series and parallel combinations of resistors",
    "detail": null
   },
   {
    "name": "Temperature dependence of resistance",
    "detail": null
   },
   {
    "name": "Internal resistance, potential difference and emf of a cell",
    "detail": null
   },
   {
    "name": "Combination of cells in series and parallel",
    "detail": null
   },
   {
    "name": "Kirchhoff's laws and their applications",
    "detail": null
   },
   {
    "name": "Wheatstone bridge",
    "detail": null
   },
   {
    "name": "Metre bridge",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 13,
  "unit_name": "Unit 13: MAGNETIC EFFECTS OF CURRENT AND MAGNETISM",
  "topics": [
   {
    "name": "Biot–Savart law and its application to a current-carrying circular loop",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Ampere's law",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Ampere's law: infinitely long current-carrying straight wire",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Ampere's law: solenoid",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Force on a moving charge in uniform magnetic and electric fields",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Force on a current-carrying conductor in a uniform magnetic field",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Force between two parallel current-carrying conductors; definition of ampere",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Torque experienced by a current loop in a uniform magnetic field",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Moving coil galvanometer and its sensitivity",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Conversion of galvanometer to ammeter and voltmeter",
    "detail": "Magnetic effects of current"
   },
   {
    "name": "Current loop as a magnetic dipole and its magnetic dipole moment",
    "detail": "Magnetism"
   },
   {
    "name": "Bar magnet as an equivalent solenoid",
    "detail": "Magnetism"
   },
   {
    "name": "Magnetic field lines",
    "detail": "Magnetism"
   },
   {
    "name": "Magnetic field due to a magnetic dipole (bar magnet) along its axis and perpendicular to its axis",
    "detail": "Magnetism"
   },
   {
    "name": "Torque on a magnetic dipole in a uniform magnetic field",
    "detail": "Magnetism"
   },
   {
    "name": "Para-, dia- and ferromagnetic substances with examples",
    "detail": "Magnetism"
   },
   {
    "name": "Effect of temperature on magnetic properties",
    "detail": "Magnetism"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 14,
  "unit_name": "Unit 14: ELECTROMAGNETIC INDUCTION AND ALTERNATING CURRENTS",
  "topics": [
   {
    "name": "Electromagnetic induction: Faraday's law",
    "detail": "Electromagnetic induction"
   },
   {
    "name": "Induced emf and current",
    "detail": "Electromagnetic induction"
   },
   {
    "name": "Lenz's law",
    "detail": "Electromagnetic induction"
   },
   {
    "name": "Eddy currents",
    "detail": "Electromagnetic induction"
   },
   {
    "name": "Self and mutual inductance",
    "detail": "Electromagnetic induction"
   },
   {
    "name": "Alternating currents",
    "detail": "Alternating currents"
   },
   {
    "name": "Peak and RMS value of alternating current/voltage",
    "detail": "Alternating currents"
   },
   {
    "name": "Reactance and impedance",
    "detail": "Alternating currents"
   },
   {
    "name": "LCR series circuit",
    "detail": "Alternating currents"
   },
   {
    "name": "Resonance",
    "detail": "Alternating currents"
   },
   {
    "name": "Power in AC circuits",
    "detail": "Alternating currents"
   },
   {
    "name": "Wattless current",
    "detail": "Alternating currents"
   },
   {
    "name": "AC generator",
    "detail": "Alternating currents"
   },
   {
    "name": "Transformer",
    "detail": "Alternating currents"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 15,
  "unit_name": "Unit 15: ELECTROMAGNETIC WAVES",
  "topics": [
   {
    "name": "Displacement current",
    "detail": null
   },
   {
    "name": "Electromagnetic waves and their characteristics",
    "detail": null
   },
   {
    "name": "Transverse nature of electromagnetic waves",
    "detail": null
   },
   {
    "name": "Electromagnetic spectrum (radio waves, microwaves, infrared, visible, ultraviolet, X-rays, gamma rays)",
    "detail": null
   },
   {
    "name": "Applications of electromagnetic waves",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 16,
  "unit_name": "Unit 16: OPTICS",
  "topics": [
   {
    "name": "Reflection of light",
    "detail": "Ray optics"
   },
   {
    "name": "Spherical mirrors; mirror formula",
    "detail": "Ray optics"
   },
   {
    "name": "Refraction of light at plane and spherical surfaces",
    "detail": "Ray optics"
   },
   {
    "name": "Thin lens formula",
    "detail": "Ray optics"
   },
   {
    "name": "Lens maker's formula",
    "detail": "Ray optics"
   },
   {
    "name": "Total internal reflection and its applications",
    "detail": "Ray optics"
   },
   {
    "name": "Magnification",
    "detail": "Ray optics"
   },
   {
    "name": "Power of a lens",
    "detail": "Ray optics"
   },
   {
    "name": "Combination of thin lenses in contact",
    "detail": "Ray optics"
   },
   {
    "name": "Refraction of light through a prism",
    "detail": "Ray optics"
   },
   {
    "name": "Microscope and its magnifying power",
    "detail": "Ray optics"
   },
   {
    "name": "Astronomical telescope (reflecting and refracting) and its magnifying power",
    "detail": "Ray optics"
   },
   {
    "name": "Wave optics: wavefront and Huygens' principle",
    "detail": "Wave optics"
   },
   {
    "name": "Laws of reflection and refraction using Huygens' principle",
    "detail": "Wave optics"
   },
   {
    "name": "Interference",
    "detail": "Wave optics"
   },
   {
    "name": "Young's double-slit experiment and expression for fringe width",
    "detail": "Wave optics"
   },
   {
    "name": "Coherent sources and sustained interference of light",
    "detail": "Wave optics"
   },
   {
    "name": "Diffraction due to a single slit; width of central maximum",
    "detail": "Wave optics"
   },
   {
    "name": "Polarization; plane-polarized light",
    "detail": "Wave optics"
   },
   {
    "name": "Brewster's law",
    "detail": "Wave optics"
   },
   {
    "name": "Uses of plane-polarized light and Polaroid",
    "detail": "Wave optics"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 17,
  "unit_name": "Unit 17: DUAL NATURE OF MATTER AND RADIATION",
  "topics": [
   {
    "name": "Dual nature of radiation",
    "detail": null
   },
   {
    "name": "Photoelectric effect",
    "detail": null
   },
   {
    "name": "Hertz and Lenard's observations",
    "detail": null
   },
   {
    "name": "Einstein's photoelectric equation",
    "detail": null
   },
   {
    "name": "Particle nature of light",
    "detail": null
   },
   {
    "name": "Matter waves: wave nature of particle",
    "detail": null
   },
   {
    "name": "de Broglie relation",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 18,
  "unit_name": "Unit 18: ATOMS AND NUCLEI",
  "topics": [
   {
    "name": "Alpha-particle scattering experiment",
    "detail": "Atoms"
   },
   {
    "name": "Rutherford's model of atom",
    "detail": "Atoms"
   },
   {
    "name": "Bohr model",
    "detail": "Atoms"
   },
   {
    "name": "Energy levels",
    "detail": "Atoms"
   },
   {
    "name": "Hydrogen spectrum",
    "detail": "Atoms"
   },
   {
    "name": "Composition and size of nucleus",
    "detail": "Nuclei"
   },
   {
    "name": "Atomic masses",
    "detail": "Nuclei"
   },
   {
    "name": "Mass–energy relation",
    "detail": "Nuclei"
   },
   {
    "name": "Mass defect",
    "detail": "Nuclei"
   },
   {
    "name": "Binding energy per nucleon and its variation with mass number",
    "detail": "Nuclei"
   },
   {
    "name": "Nuclear fission",
    "detail": "Nuclei"
   },
   {
    "name": "Nuclear fusion",
    "detail": "Nuclei"
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 19,
  "unit_name": "Unit 19: ELECTRONIC DEVICES",
  "topics": [
   {
    "name": "Semiconductors",
    "detail": null
   },
   {
    "name": "Semiconductor diode: I–V characteristics in forward and reverse bias",
    "detail": null
   },
   {
    "name": "Diode as a rectifier",
    "detail": null
   },
   {
    "name": "I–V characteristics of LED",
    "detail": null
   },
   {
    "name": "Photodiode",
    "detail": null
   },
   {
    "name": "Solar cell",
    "detail": null
   },
   {
    "name": "Zener diode",
    "detail": null
   },
   {
    "name": "Zener diode as a voltage regulator",
    "detail": null
   },
   {
    "name": "Logic gates (OR, AND, NOT, NAND and NOR)",
    "detail": null
   }
  ]
 },
 {
  "subject": "Physics",
  "unit_order": 20,
  "unit_name": "Unit 20: EXPERIMENTAL SKILLS",
  "topics": [
   {
    "name": "Vernier calipers: its use to measure the internal and external diameter and depth of a vessel",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Screw gauge: its use to determine thickness/diameter of thin sheet/wire",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Simple pendulum: dissipation of energy by plotting a graph between the square of amplitude and time",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Metre scale: the mass of a given object by the principle of moments",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Young's modulus of elasticity of the material of a metallic wire",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Surface tension of water by capillary rise and effect of detergents",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Coefficient of viscosity of a given viscous liquid by measuring terminal velocity of a given spherical body",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Speed of sound in air at room temperature using a resonance tube",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Specific heat capacity of a given (i) solid and (ii) liquid by method of mixtures",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Resistivity of the material of a given wire using a metre bridge",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Resistance of a given wire using Ohm's law",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Resistance and figure of merit of a galvanometer by half deflection method",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Focal length of (i) convex mirror, (ii) concave mirror and (iii) convex lens, using the parallax method",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Plot of the angle of deviation vs angle of incidence for a triangular prism",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Refractive index of a glass slab using a travelling microscope",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Characteristic curves of a p-n junction diode in forward and reverse bias",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Characteristic curves of a Zener diode and finding reverse breakdown voltage",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   },
   {
    "name": "Identification of diode, LED, resistor and capacitor from a mixed collection of such items",
    "detail": "Familiarity with the basic approach and observations of the experiments and activities"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 1,
  "unit_name": "Unit 1: SOME BASIC CONCEPTS IN CHEMISTRY",
  "topics": [
   {
    "name": "Matter and its nature",
    "detail": "Physical Chemistry"
   },
   {
    "name": "Dalton's atomic theory",
    "detail": "Physical Chemistry"
   },
   {
    "name": "Concept of atom, molecule, element and compound",
    "detail": "Physical Chemistry"
   },
   {
    "name": "Laws of chemical combination",
    "detail": "Physical Chemistry"
   },
   {
    "name": "Atomic and molecular masses",
    "detail": "Physical Chemistry"
   },
   {
    "name": "Mole concept and molar mass",
    "detail": "Physical Chemistry"
   },
   {
    "name": "Percentage composition",
    "detail": "Physical Chemistry"
   },
   {
    "name": "Empirical and molecular formulae",
    "detail": "Physical Chemistry"
   },
   {
    "name": "Chemical equations and stoichiometry",
    "detail": "Physical Chemistry"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 2,
  "unit_name": "Unit 2: ATOMIC STRUCTURE",
  "topics": [
   {
    "name": "Nature of electromagnetic radiation",
    "detail": "Bohr model"
   },
   {
    "name": "Photoelectric effect",
    "detail": "Bohr model"
   },
   {
    "name": "Spectrum of the hydrogen atom",
    "detail": "Bohr model"
   },
   {
    "name": "Bohr model of the hydrogen atom: its postulates",
    "detail": "Bohr model"
   },
   {
    "name": "Bohr model: derivation of the relations for the energy of the electron and radii of the different orbits",
    "detail": "Bohr model"
   },
   {
    "name": "Limitations of Bohr's model",
    "detail": "Bohr model"
   },
   {
    "name": "Dual nature of matter; de Broglie's relationship",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Heisenberg uncertainty principle",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Elementary ideas of quantum mechanics",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Quantum mechanical model of the atom and its important features",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Concept of atomic orbitals as one-electron wave functions",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Variation of ψ and ψ² with r for 1s and 2s orbitals",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Quantum numbers (principal, angular momentum and magnetic) and their significance",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Shapes of s, p and d orbitals",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Electron spin and spin quantum number",
    "detail": "Quantum mechanical model"
   },
   {
    "name": "Rules for filling electrons in orbitals: Aufbau principle",
    "detail": "Electronic configuration"
   },
   {
    "name": "Pauli's exclusion principle",
    "detail": "Electronic configuration"
   },
   {
    "name": "Hund's rule",
    "detail": "Electronic configuration"
   },
   {
    "name": "Electronic configuration of elements",
    "detail": "Electronic configuration"
   },
   {
    "name": "Extra stability of half-filled and completely filled orbitals",
    "detail": "Electronic configuration"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 3,
  "unit_name": "Unit 3: CHEMICAL BONDING AND MOLECULAR STRUCTURE",
  "topics": [
   {
    "name": "Kossel–Lewis approach to chemical bond formation",
    "detail": null
   },
   {
    "name": "Concept of ionic and covalent bonds",
    "detail": null
   },
   {
    "name": "Ionic bonding: formation of ionic bonds",
    "detail": "Ionic bonding"
   },
   {
    "name": "Ionic bonding: factors affecting the formation of ionic bonds",
    "detail": "Ionic bonding"
   },
   {
    "name": "Ionic bonding: calculation of lattice enthalpy",
    "detail": "Ionic bonding"
   },
   {
    "name": "Covalent bonding: concept of electronegativity",
    "detail": "Covalent bonding"
   },
   {
    "name": "Fajan's rule",
    "detail": "Covalent bonding"
   },
   {
    "name": "Dipole moment",
    "detail": "Covalent bonding"
   },
   {
    "name": "Valence Shell Electron Pair Repulsion (VSEPR) theory and shapes of simple molecules",
    "detail": "Covalent bonding"
   },
   {
    "name": "Valence bond theory and its important features",
    "detail": "Quantum mechanical approach to covalent bonding"
   },
   {
    "name": "Concept of hybridization involving s, p and d orbitals",
    "detail": "Quantum mechanical approach to covalent bonding"
   },
   {
    "name": "Resonance",
    "detail": "Quantum mechanical approach to covalent bonding"
   },
   {
    "name": "Molecular orbital theory and its important features",
    "detail": "Molecular orbital theory"
   },
   {
    "name": "LCAOs",
    "detail": "Molecular orbital theory"
   },
   {
    "name": "Types of molecular orbitals (bonding, antibonding)",
    "detail": "Molecular orbital theory"
   },
   {
    "name": "Sigma and pi bonds",
    "detail": "Molecular orbital theory"
   },
   {
    "name": "Molecular orbital electronic configurations of homonuclear diatomic molecules",
    "detail": "Molecular orbital theory"
   },
   {
    "name": "Concept of bond order, bond length and bond energy",
    "detail": "Molecular orbital theory"
   },
   {
    "name": "Elementary idea of metallic bonding",
    "detail": null
   },
   {
    "name": "Hydrogen bonding and its applications",
    "detail": null
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 4,
  "unit_name": "Unit 4: CHEMICAL THERMODYNAMICS",
  "topics": [
   {
    "name": "System and surroundings",
    "detail": "Fundamentals of thermodynamics"
   },
   {
    "name": "Extensive and intensive properties",
    "detail": "Fundamentals of thermodynamics"
   },
   {
    "name": "State functions",
    "detail": "Fundamentals of thermodynamics"
   },
   {
    "name": "Types of processes",
    "detail": "Fundamentals of thermodynamics"
   },
   {
    "name": "First law of thermodynamics: concept of work, heat, internal energy and enthalpy",
    "detail": "First law of thermodynamics"
   },
   {
    "name": "Heat capacity and molar heat capacity",
    "detail": "First law of thermodynamics"
   },
   {
    "name": "Hess's law of constant heat summation",
    "detail": "First law of thermodynamics"
   },
   {
    "name": "Enthalpies of bond dissociation, combustion and formation",
    "detail": "First law of thermodynamics"
   },
   {
    "name": "Enthalpies of atomization, sublimation and phase transition",
    "detail": "First law of thermodynamics"
   },
   {
    "name": "Enthalpies of hydration, ionization and solution",
    "detail": "First law of thermodynamics"
   },
   {
    "name": "Second law of thermodynamics: spontaneity of processes",
    "detail": "Second law of thermodynamics"
   },
   {
    "name": "ΔS of the universe and ΔG of the system as criteria for spontaneity",
    "detail": "Second law of thermodynamics"
   },
   {
    "name": "ΔG° (standard Gibbs energy change) and equilibrium constant",
    "detail": "Second law of thermodynamics"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 5,
  "unit_name": "Unit 5: SOLUTIONS",
  "topics": [
   {
    "name": "Expressing concentration of a solution: molality, molarity and mole fraction",
    "detail": null
   },
   {
    "name": "Expressing concentration of a solution: percentage (by volume and mass both)",
    "detail": null
   },
   {
    "name": "Vapour pressure of solutions and Raoult's law",
    "detail": null
   },
   {
    "name": "Ideal and non-ideal solutions",
    "detail": null
   },
   {
    "name": "Vapour pressure–composition plots for ideal and non-ideal solutions",
    "detail": null
   },
   {
    "name": "Colligative properties of dilute solutions: relative lowering of vapour pressure",
    "detail": null
   },
   {
    "name": "Colligative properties: depression of freezing point",
    "detail": null
   },
   {
    "name": "Colligative properties: elevation of boiling point",
    "detail": null
   },
   {
    "name": "Colligative properties: osmotic pressure",
    "detail": null
   },
   {
    "name": "Determination of molecular mass using colligative properties",
    "detail": null
   },
   {
    "name": "Abnormal value of molar mass",
    "detail": null
   },
   {
    "name": "van't Hoff factor and its significance",
    "detail": null
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 6,
  "unit_name": "Unit 6: EQUILIBRIUM",
  "topics": [
   {
    "name": "Meaning of equilibrium; concept of dynamic equilibrium",
    "detail": null
   },
   {
    "name": "Solid–liquid, liquid–gas and solid–gas equilibria",
    "detail": "Equilibria involving physical processes"
   },
   {
    "name": "Henry's law",
    "detail": "Equilibria involving physical processes"
   },
   {
    "name": "General characteristics of equilibrium involving physical processes",
    "detail": "Equilibria involving physical processes"
   },
   {
    "name": "Law of chemical equilibrium",
    "detail": "Equilibrium involving chemical processes"
   },
   {
    "name": "Equilibrium constants (Kp and Kc) and their significance",
    "detail": "Equilibrium involving chemical processes"
   },
   {
    "name": "Significance of ΔG and ΔG° in chemical equilibrium",
    "detail": "Equilibrium involving chemical processes"
   },
   {
    "name": "Factors affecting equilibrium: concentration, pressure, temperature and the effect of catalyst",
    "detail": "Equilibrium involving chemical processes"
   },
   {
    "name": "Le Chatelier's principle",
    "detail": "Equilibrium involving chemical processes"
   },
   {
    "name": "Weak and strong electrolytes; ionization of electrolytes",
    "detail": "Ionic equilibrium"
   },
   {
    "name": "Concepts of acids and bases (Arrhenius, Bronsted–Lowry and Lewis) and their ionization",
    "detail": "Ionic equilibrium"
   },
   {
    "name": "Acid–base equilibria (including multistage ionization) and ionization constants",
    "detail": "Ionic equilibrium"
   },
   {
    "name": "Ionization of water; pH scale",
    "detail": "Ionic equilibrium"
   },
   {
    "name": "Common ion effect",
    "detail": "Ionic equilibrium"
   },
   {
    "name": "Hydrolysis of salts and pH of their solutions",
    "detail": "Ionic equilibrium"
   },
   {
    "name": "Solubility of sparingly soluble salts and solubility products",
    "detail": "Ionic equilibrium"
   },
   {
    "name": "Buffer solutions",
    "detail": "Ionic equilibrium"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 7,
  "unit_name": "Unit 7: REDOX REACTIONS AND ELECTROCHEMISTRY",
  "topics": [
   {
    "name": "Electronic concepts of oxidation and reduction",
    "detail": "Redox reactions"
   },
   {
    "name": "Redox reactions",
    "detail": "Redox reactions"
   },
   {
    "name": "Oxidation number and rules for assigning oxidation number",
    "detail": "Redox reactions"
   },
   {
    "name": "Balancing of redox reactions",
    "detail": "Redox reactions"
   },
   {
    "name": "Electrolytic and metallic conduction",
    "detail": "Conductance"
   },
   {
    "name": "Conductance in electrolytic solutions",
    "detail": "Conductance"
   },
   {
    "name": "Molar conductivities and their variation with concentration",
    "detail": "Conductance"
   },
   {
    "name": "Kohlrausch's law and its applications",
    "detail": "Conductance"
   },
   {
    "name": "Electrochemical cells: electrolytic and galvanic cells",
    "detail": "Electrochemical cells"
   },
   {
    "name": "Different types of electrodes",
    "detail": "Electrochemical cells"
   },
   {
    "name": "Electrode potentials including standard electrode potential",
    "detail": "Electrochemical cells"
   },
   {
    "name": "Half-cell and cell reactions",
    "detail": "Electrochemical cells"
   },
   {
    "name": "emf of a galvanic cell and its measurement",
    "detail": "Electrochemical cells"
   },
   {
    "name": "Nernst equation and its applications",
    "detail": "Electrochemical cells"
   },
   {
    "name": "Relationship between cell potential and Gibbs' energy change",
    "detail": "Electrochemical cells"
   },
   {
    "name": "Dry cell and lead accumulator",
    "detail": "Electrochemical cells"
   },
   {
    "name": "Fuel cells",
    "detail": "Electrochemical cells"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 8,
  "unit_name": "Unit 8: CHEMICAL KINETICS",
  "topics": [
   {
    "name": "Rate of a chemical reaction",
    "detail": null
   },
   {
    "name": "Factors affecting the rate of reactions: concentration, temperature, pressure and catalyst",
    "detail": null
   },
   {
    "name": "Elementary and complex reactions",
    "detail": null
   },
   {
    "name": "Order and molecularity of reactions",
    "detail": null
   },
   {
    "name": "Rate law, rate constant and its units",
    "detail": null
   },
   {
    "name": "Zero-order reactions: differential and integral forms, characteristics and half-life",
    "detail": null
   },
   {
    "name": "First-order reactions: differential and integral forms, characteristics and half-life",
    "detail": null
   },
   {
    "name": "Effect of temperature on the rate of reactions",
    "detail": null
   },
   {
    "name": "Arrhenius theory",
    "detail": null
   },
   {
    "name": "Activation energy and its calculation",
    "detail": null
   },
   {
    "name": "Collision theory of bimolecular gaseous reactions (no derivation)",
    "detail": null
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 9,
  "unit_name": "Unit 9: CLASSIFICATION OF ELEMENTS AND PERIODICITY IN PROPERTIES",
  "topics": [
   {
    "name": "Modern periodic law and present form of the periodic table",
    "detail": "Inorganic Chemistry"
   },
   {
    "name": "s, p, d and f block elements",
    "detail": "Inorganic Chemistry"
   },
   {
    "name": "Periodic trends: atomic and ionic radii",
    "detail": "Inorganic Chemistry"
   },
   {
    "name": "Periodic trends: ionization enthalpy",
    "detail": "Inorganic Chemistry"
   },
   {
    "name": "Periodic trends: electron gain enthalpy",
    "detail": "Inorganic Chemistry"
   },
   {
    "name": "Periodic trends: valence and oxidation states",
    "detail": "Inorganic Chemistry"
   },
   {
    "name": "Periodic trends: chemical reactivity",
    "detail": "Inorganic Chemistry"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 10,
  "unit_name": "Unit 10: P- BLOCK ELEMENTS",
  "topics": [
   {
    "name": "General introduction: electronic configuration of p-block elements",
    "detail": "Group 13 to Group 18 elements"
   },
   {
    "name": "General trends in physical and chemical properties across the periods and down the groups",
    "detail": "Group 13 to Group 18 elements"
   },
   {
    "name": "Unique behaviour of the first element in each group",
    "detail": "Group 13 to Group 18 elements"
   },
   {
    "name": "Group 13 elements: electronic configuration, general trends and unique behaviour of the first element",
    "detail": "Group 13 to Group 18 elements"
   },
   {
    "name": "Group 14 elements: electronic configuration, general trends and unique behaviour of the first element",
    "detail": "Group 13 to Group 18 elements"
   },
   {
    "name": "Group 15 elements: electronic configuration, general trends and unique behaviour of the first element",
    "detail": "Group 13 to Group 18 elements"
   },
   {
    "name": "Group 16 elements: electronic configuration, general trends and unique behaviour of the first element",
    "detail": "Group 13 to Group 18 elements"
   },
   {
    "name": "Group 17 elements: electronic configuration, general trends and unique behaviour of the first element",
    "detail": "Group 13 to Group 18 elements"
   },
   {
    "name": "Group 18 elements: electronic configuration, general trends and unique behaviour of the first element",
    "detail": "Group 13 to Group 18 elements"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 11,
  "unit_name": "Unit 11: d - and f- BLOCK ELEMENTS",
  "topics": [
   {
    "name": "Transition elements: general introduction and electronic configuration",
    "detail": "Transition elements"
   },
   {
    "name": "Transition elements: occurrence and characteristics",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: general trends in physical properties",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: ionization enthalpy",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: oxidation states",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: atomic radii",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: colour",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: catalytic behaviour",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: magnetic properties",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: complex formation",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: interstitial compounds",
    "detail": "Transition elements"
   },
   {
    "name": "First-row transition elements: alloy formation",
    "detail": "Transition elements"
   },
   {
    "name": "Preparation, properties and uses of K₂Cr₂O₇",
    "detail": "Transition elements"
   },
   {
    "name": "Preparation, properties and uses of KMnO₄",
    "detail": "Transition elements"
   },
   {
    "name": "Lanthanoids: electronic configuration and oxidation states",
    "detail": "Inner transition elements"
   },
   {
    "name": "Lanthanoid contraction",
    "detail": "Inner transition elements"
   },
   {
    "name": "Actinoids: electronic configuration and oxidation states",
    "detail": "Inner transition elements"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 12,
  "unit_name": "Unit 12: CO-ORDINATION COMPOUNDS",
  "topics": [
   {
    "name": "Introduction to coordination compounds",
    "detail": null
   },
   {
    "name": "Werner's theory",
    "detail": null
   },
   {
    "name": "Ligands, coordination number, denticity and chelation",
    "detail": null
   },
   {
    "name": "IUPAC nomenclature of mononuclear coordination compounds",
    "detail": null
   },
   {
    "name": "Isomerism in coordination compounds",
    "detail": null
   },
   {
    "name": "Bonding: valence bond approach",
    "detail": null
   },
   {
    "name": "Bonding: basic ideas of crystal field theory",
    "detail": null
   },
   {
    "name": "Colour and magnetic properties",
    "detail": null
   },
   {
    "name": "Importance of coordination compounds (in qualitative analysis, extraction of metals and in biological systems)",
    "detail": null
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 13,
  "unit_name": "Unit 13: PURIFICATION AND CHARACTERISATION OF ORGANIC COMPOUNDS",
  "topics": [
   {
    "name": "Purification: crystallization",
    "detail": "Purification"
   },
   {
    "name": "Purification: sublimation",
    "detail": "Purification"
   },
   {
    "name": "Purification: distillation",
    "detail": "Purification"
   },
   {
    "name": "Purification: differential extraction",
    "detail": "Purification"
   },
   {
    "name": "Purification: chromatography — principles and applications",
    "detail": "Purification"
   },
   {
    "name": "Qualitative analysis: detection of nitrogen, sulphur, phosphorus and halogens",
    "detail": "Qualitative analysis"
   },
   {
    "name": "Quantitative analysis: estimation of carbon and hydrogen",
    "detail": "Quantitative analysis (basic principles only)"
   },
   {
    "name": "Quantitative analysis: estimation of nitrogen",
    "detail": "Quantitative analysis (basic principles only)"
   },
   {
    "name": "Quantitative analysis: estimation of halogens",
    "detail": "Quantitative analysis (basic principles only)"
   },
   {
    "name": "Quantitative analysis: estimation of sulphur and phosphorus",
    "detail": "Quantitative analysis (basic principles only)"
   },
   {
    "name": "Calculations of empirical and molecular formulae",
    "detail": "Quantitative analysis (basic principles only)"
   },
   {
    "name": "Numerical problems in organic quantitative analysis",
    "detail": "Quantitative analysis (basic principles only)"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 14,
  "unit_name": "Unit 14: SOME BASIC PRINCIPLES OF ORGANIC CHEMISTRY",
  "topics": [
   {
    "name": "Tetravalency of carbon",
    "detail": null
   },
   {
    "name": "Shapes of simple molecules: hybridization (s and p)",
    "detail": null
   },
   {
    "name": "Classification of organic compounds based on functional groups, including those containing halogens, oxygen, nitrogen and sulphur",
    "detail": null
   },
   {
    "name": "Homologous series",
    "detail": null
   },
   {
    "name": "Isomerism: structural and stereoisomerism",
    "detail": null
   },
   {
    "name": "Nomenclature (trivial and IUPAC)",
    "detail": null
   },
   {
    "name": "Covalent bond fission: homolytic and heterolytic",
    "detail": "Covalent bond fission"
   },
   {
    "name": "Free radicals, carbocations and carbanions",
    "detail": "Covalent bond fission"
   },
   {
    "name": "Stability of carbocations and free radicals",
    "detail": "Covalent bond fission"
   },
   {
    "name": "Electrophiles and nucleophiles",
    "detail": "Covalent bond fission"
   },
   {
    "name": "Electronic displacement: inductive effect",
    "detail": "Electronic displacement in a covalent bond"
   },
   {
    "name": "Electronic displacement: electromeric effect",
    "detail": "Electronic displacement in a covalent bond"
   },
   {
    "name": "Electronic displacement: resonance",
    "detail": "Electronic displacement in a covalent bond"
   },
   {
    "name": "Electronic displacement: hyperconjugation",
    "detail": "Electronic displacement in a covalent bond"
   },
   {
    "name": "Organic reactions: substitution",
    "detail": "Common types of organic reactions"
   },
   {
    "name": "Organic reactions: addition",
    "detail": "Common types of organic reactions"
   },
   {
    "name": "Organic reactions: elimination",
    "detail": "Common types of organic reactions"
   },
   {
    "name": "Organic reactions: rearrangement",
    "detail": "Common types of organic reactions"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 15,
  "unit_name": "Unit 15: HYDROCARBONS",
  "topics": [
   {
    "name": "Hydrocarbons: classification, isomerism and IUPAC nomenclature",
    "detail": null
   },
   {
    "name": "Hydrocarbons: general methods of preparation, properties and reactions",
    "detail": null
   },
   {
    "name": "Alkanes: conformations — Sawhorse and Newman projections (of ethane)",
    "detail": "Alkanes"
   },
   {
    "name": "Alkanes: mechanism of halogenation",
    "detail": "Alkanes"
   },
   {
    "name": "Alkenes: geometrical isomerism",
    "detail": "Alkenes"
   },
   {
    "name": "Alkenes: mechanism of electrophilic addition",
    "detail": "Alkenes"
   },
   {
    "name": "Alkenes: addition of hydrogen, halogens, water and hydrogen halides (Markownikoff's and peroxide effect)",
    "detail": "Alkenes"
   },
   {
    "name": "Alkenes: ozonolysis and polymerization",
    "detail": "Alkenes"
   },
   {
    "name": "Alkynes: acidic character",
    "detail": "Alkynes"
   },
   {
    "name": "Alkynes: addition of hydrogen, halogens, water and hydrogen halides",
    "detail": "Alkynes"
   },
   {
    "name": "Alkynes: polymerization",
    "detail": "Alkynes"
   },
   {
    "name": "Aromatic hydrocarbons: nomenclature",
    "detail": "Aromatic hydrocarbons"
   },
   {
    "name": "Benzene: structure and aromaticity",
    "detail": "Aromatic hydrocarbons"
   },
   {
    "name": "Mechanism of electrophilic substitution: halogenation and nitration",
    "detail": "Aromatic hydrocarbons"
   },
   {
    "name": "Friedel–Crafts alkylation and acylation",
    "detail": "Aromatic hydrocarbons"
   },
   {
    "name": "Directive influence of the functional group in mono-substituted benzene",
    "detail": "Aromatic hydrocarbons"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 16,
  "unit_name": "Unit 16: ORGANIC COMPOUNDS CONTAINING HALOGENS",
  "topics": [
   {
    "name": "General methods of preparation, properties and reactions",
    "detail": null
   },
   {
    "name": "Nature of C–X bond",
    "detail": null
   },
   {
    "name": "Mechanisms of substitution reactions",
    "detail": null
   },
   {
    "name": "Uses of organic compounds containing halogens",
    "detail": null
   },
   {
    "name": "Environmental effects of chloroform, iodoform, freons and DDT",
    "detail": null
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 17,
  "unit_name": "Unit 17: ORGANIC COMPOUNDS CONTAINING OXYGEN",
  "topics": [
   {
    "name": "General methods of preparation, properties, reactions and uses",
    "detail": null
   },
   {
    "name": "Alcohols: identification of primary, secondary and tertiary alcohols",
    "detail": "Alcohols, phenols and ethers"
   },
   {
    "name": "Alcohols: mechanism of dehydration",
    "detail": "Alcohols, phenols and ethers"
   },
   {
    "name": "Phenols: acidic nature",
    "detail": "Alcohols, phenols and ethers"
   },
   {
    "name": "Phenols: electrophilic substitution reactions — halogenation, nitration and sulphonation",
    "detail": "Alcohols, phenols and ethers"
   },
   {
    "name": "Phenols: Reimer–Tiemann reaction",
    "detail": "Alcohols, phenols and ethers"
   },
   {
    "name": "Ethers: structure",
    "detail": "Alcohols, phenols and ethers"
   },
   {
    "name": "Aldehydes and ketones: nature of carbonyl group",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Nucleophilic addition to >C=O group",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Relative reactivities of aldehydes and ketones",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Nucleophilic addition reactions (addition of HCN, NH₃ and its derivatives)",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Grignard reagent",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Aldehydes and ketones: oxidation",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Aldehydes and ketones: reduction (Wolff–Kishner and Clemmensen)",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Acidity of α-hydrogen",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Aldol condensation",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Cannizzaro reaction",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Haloform reaction",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Chemical tests to distinguish between aldehydes and ketones",
    "detail": "Aldehydes and ketones"
   },
   {
    "name": "Carboxylic acids: acidic strength and factors affecting it",
    "detail": "Carboxylic acids"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 18,
  "unit_name": "Unit 18: ORGANIC COMPOUNDS CONTAINING NITROGEN",
  "topics": [
   {
    "name": "General methods of preparation, properties, reactions and uses",
    "detail": null
   },
   {
    "name": "Amines: nomenclature, classification and structure",
    "detail": "Amines"
   },
   {
    "name": "Amines: basic character",
    "detail": "Amines"
   },
   {
    "name": "Amines: identification of primary, secondary and tertiary amines",
    "detail": "Amines"
   },
   {
    "name": "Diazonium salts: importance in synthetic organic chemistry",
    "detail": "Diazonium salts"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 19,
  "unit_name": "Unit 19: BIOMOLECULES",
  "topics": [
   {
    "name": "General introduction and importance of biomolecules",
    "detail": null
   },
   {
    "name": "Carbohydrates: classification; aldoses and ketoses",
    "detail": "Carbohydrates"
   },
   {
    "name": "Monosaccharides (glucose and fructose)",
    "detail": "Carbohydrates"
   },
   {
    "name": "Constituent monosaccharides of oligosaccharides (sucrose, lactose and maltose)",
    "detail": "Carbohydrates"
   },
   {
    "name": "Proteins: elementary idea of α-amino acids, peptide bond and polypeptides",
    "detail": "Proteins"
   },
   {
    "name": "Proteins: primary, secondary, tertiary and quaternary structure (qualitative idea only)",
    "detail": "Proteins"
   },
   {
    "name": "Denaturation of proteins",
    "detail": "Proteins"
   },
   {
    "name": "Enzymes",
    "detail": "Proteins"
   },
   {
    "name": "Vitamins: classification and functions",
    "detail": "Vitamins"
   },
   {
    "name": "Nucleic acids: chemical constitution of DNA and RNA",
    "detail": "Nucleic acids"
   },
   {
    "name": "Biological functions of nucleic acids",
    "detail": "Nucleic acids"
   },
   {
    "name": "Hormones (general introduction)",
    "detail": "Hormones"
   }
  ]
 },
 {
  "subject": "Chemistry",
  "unit_order": 20,
  "unit_name": "Unit 20: PRINCIPLES RELATED TO PRACTICAL CHEMISTRY",
  "topics": [
   {
    "name": "Detection of extra elements (nitrogen, sulphur, halogens) in organic compounds",
    "detail": "Detection in organic compounds"
   },
   {
    "name": "Detection of functional groups: hydroxyl (alcoholic and phenolic)",
    "detail": "Detection in organic compounds"
   },
   {
    "name": "Detection of functional groups: carbonyl (aldehyde and ketones)",
    "detail": "Detection in organic compounds"
   },
   {
    "name": "Detection of functional groups: carboxyl and amino groups",
    "detail": "Detection in organic compounds"
   },
   {
    "name": "Preparation of inorganic compounds: Mohr's salt, potash alum",
    "detail": "Chemistry involved in preparations"
   },
   {
    "name": "Preparation of organic compounds: acetanilide, p-nitroacetanilide, aniline yellow, iodoform",
    "detail": "Chemistry involved in preparations"
   },
   {
    "name": "Titrimetric exercises: acids, bases and the use of indicators",
    "detail": "Chemistry involved in the titrimetric exercises"
   },
   {
    "name": "Titrimetric exercises: oxalic acid vs KMnO₄",
    "detail": "Chemistry involved in the titrimetric exercises"
   },
   {
    "name": "Titrimetric exercises: Mohr's salt vs KMnO₄",
    "detail": "Chemistry involved in the titrimetric exercises"
   },
   {
    "name": "Qualitative salt analysis — cations: Pb²⁺, Cu²⁺, Al³⁺, Fe³⁺, Zn²⁺, Ni²⁺, Ca²⁺, Ba²⁺, Mg²⁺, NH₄⁺",
    "detail": "Chemical principles involved in the qualitative salt analysis"
   },
   {
    "name": "Qualitative salt analysis — anions: CO₃²⁻, S²⁻, SO₄²⁻, NO₃⁻, NO₂⁻, Cl⁻, Br⁻, I⁻ (insoluble salts excluded)",
    "detail": "Chemical principles involved in the qualitative salt analysis"
   },
   {
    "name": "Enthalpy of solution of CuSO₄",
    "detail": "Chemical principles involved in experiments"
   },
   {
    "name": "Enthalpy of neutralization of strong acid and strong base",
    "detail": "Chemical principles involved in experiments"
   },
   {
    "name": "Preparation of lyophilic and lyophobic sols",
    "detail": "Chemical principles involved in experiments"
   },
   {
    "name": "Kinetic study of the reaction of iodide ions with hydrogen peroxide at room temperature",
    "detail": "Chemical principles involved in experiments"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 1,
  "unit_name": "Unit 1: Diversity in Living World",
  "topics": [
   {
    "name": "What is living?",
    "detail": "The living world"
   },
   {
    "name": "Biodiversity; need for classification",
    "detail": "The living world"
   },
   {
    "name": "Taxonomy and systematics",
    "detail": "The living world"
   },
   {
    "name": "Concept of species and taxonomical hierarchy",
    "detail": "The living world"
   },
   {
    "name": "Binomial nomenclature",
    "detail": "The living world"
   },
   {
    "name": "Five kingdom classification",
    "detail": "Biological classification"
   },
   {
    "name": "Monera: salient features and classification into major groups",
    "detail": "Biological classification"
   },
   {
    "name": "Protista: salient features and classification into major groups",
    "detail": "Biological classification"
   },
   {
    "name": "Fungi: salient features and classification into major groups",
    "detail": "Biological classification"
   },
   {
    "name": "Lichens",
    "detail": "Biological classification"
   },
   {
    "name": "Viruses and viroids",
    "detail": "Biological classification"
   },
   {
    "name": "Salient features and classification of plants into major groups",
    "detail": "Plant kingdom"
   },
   {
    "name": "Algae: three to five salient and distinguishing features and at least two examples",
    "detail": "Plant kingdom"
   },
   {
    "name": "Bryophytes: three to five salient and distinguishing features and at least two examples",
    "detail": "Plant kingdom"
   },
   {
    "name": "Pteridophytes: three to five salient and distinguishing features and at least two examples",
    "detail": "Plant kingdom"
   },
   {
    "name": "Gymnosperms: three to five salient and distinguishing features and at least two examples",
    "detail": "Plant kingdom"
   },
   {
    "name": "Salient features and classification of animals: non-chordates up to phyla level (three to five salient features and at least two examples)",
    "detail": "Animal kingdom"
   },
   {
    "name": "Salient features and classification of animals: chordates up to classes level (three to five salient features and at least two examples)",
    "detail": "Animal kingdom"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 2,
  "unit_name": "Unit 2: Structural Organisation in Animals and Plants",
  "topics": [
   {
    "name": "Morphology and modifications",
    "detail": "Flowering plants"
   },
   {
    "name": "Plant tissues",
    "detail": "Flowering plants"
   },
   {
    "name": "Anatomy and functions of different parts of flowering plants",
    "detail": "Flowering plants"
   },
   {
    "name": "Flowering plants: root",
    "detail": "Flowering plants"
   },
   {
    "name": "Flowering plants: stem",
    "detail": "Flowering plants"
   },
   {
    "name": "Flowering plants: leaf",
    "detail": "Flowering plants"
   },
   {
    "name": "Flowering plants: inflorescence — cymose and racemose",
    "detail": "Flowering plants"
   },
   {
    "name": "Flowering plants: flower",
    "detail": "Flowering plants"
   },
   {
    "name": "Flowering plants: fruit",
    "detail": "Flowering plants"
   },
   {
    "name": "Flowering plants: seed",
    "detail": "Flowering plants"
   },
   {
    "name": "Family Malvaceae",
    "detail": "Flowering plants"
   },
   {
    "name": "Family Cruciferae",
    "detail": "Flowering plants"
   },
   {
    "name": "Family Leguminosae",
    "detail": "Flowering plants"
   },
   {
    "name": "Family Compositae",
    "detail": "Flowering plants"
   },
   {
    "name": "Family Gramineae",
    "detail": "Flowering plants"
   },
   {
    "name": "Animal tissues",
    "detail": "Animals"
   },
   {
    "name": "Frog: morphology (brief account only)",
    "detail": "Animals"
   },
   {
    "name": "Frog: anatomy and functions of the digestive system",
    "detail": "Animals"
   },
   {
    "name": "Frog: anatomy and functions of the circulatory system",
    "detail": "Animals"
   },
   {
    "name": "Frog: anatomy and functions of the respiratory system",
    "detail": "Animals"
   },
   {
    "name": "Frog: anatomy and functions of the nervous system",
    "detail": "Animals"
   },
   {
    "name": "Frog: anatomy and functions of the reproductive system",
    "detail": "Animals"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 3,
  "unit_name": "Unit 3: Cell Structure and Function",
  "topics": [
   {
    "name": "Cell theory and cell as the basic unit of life",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Structure of prokaryotic and eukaryotic cells",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Plant cell and animal cell",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Cell envelope, cell membrane and cell wall",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Cell organelles: structure and function",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Endomembrane system: endoplasmic reticulum, Golgi bodies, lysosomes and vacuoles",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Mitochondria",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Ribosomes",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Plastids",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Microbodies",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Cytoskeleton, cilia, flagella and centrioles (ultrastructure and function)",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Nucleus: nuclear membrane, chromatin and nucleolus",
    "detail": "Cell: the unit of life"
   },
   {
    "name": "Biomolecules: structure and function of proteins",
    "detail": "Chemical constituents of living cells"
   },
   {
    "name": "Biomolecules: structure and function of carbohydrates",
    "detail": "Chemical constituents of living cells"
   },
   {
    "name": "Biomolecules: structure and function of lipids",
    "detail": "Chemical constituents of living cells"
   },
   {
    "name": "Biomolecules: structure and function of nucleic acids",
    "detail": "Chemical constituents of living cells"
   },
   {
    "name": "Enzymes: types and properties",
    "detail": "Chemical constituents of living cells"
   },
   {
    "name": "Enzymes: enzyme action",
    "detail": "Chemical constituents of living cells"
   },
   {
    "name": "Enzymes: classification and nomenclature",
    "detail": "Chemical constituents of living cells"
   },
   {
    "name": "Cell cycle",
    "detail": "Cell division"
   },
   {
    "name": "Mitosis and its significance",
    "detail": "Cell division"
   },
   {
    "name": "Meiosis and its significance",
    "detail": "Cell division"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 4,
  "unit_name": "Unit 4: Plant Physiology",
  "topics": [
   {
    "name": "Photosynthesis as a means of autotrophic nutrition",
    "detail": "Photosynthesis"
   },
   {
    "name": "Site of photosynthesis",
    "detail": "Photosynthesis"
   },
   {
    "name": "Pigments involved in photosynthesis (elementary idea)",
    "detail": "Photosynthesis"
   },
   {
    "name": "Photochemical and biosynthetic phases of photosynthesis",
    "detail": "Photosynthesis"
   },
   {
    "name": "Cyclic and non-cyclic photophosphorylation",
    "detail": "Photosynthesis"
   },
   {
    "name": "Chemiosmotic hypothesis",
    "detail": "Photosynthesis"
   },
   {
    "name": "Photorespiration",
    "detail": "Photosynthesis"
   },
   {
    "name": "C3 and C4 pathways",
    "detail": "Photosynthesis"
   },
   {
    "name": "Factors affecting photosynthesis",
    "detail": "Photosynthesis"
   },
   {
    "name": "Respiration in plants: exchange of gases",
    "detail": "Respiration"
   },
   {
    "name": "Cellular respiration: glycolysis",
    "detail": "Respiration"
   },
   {
    "name": "Cellular respiration: fermentation (anaerobic)",
    "detail": "Respiration"
   },
   {
    "name": "Cellular respiration: TCA cycle",
    "detail": "Respiration"
   },
   {
    "name": "Cellular respiration: electron transport system (aerobic)",
    "detail": "Respiration"
   },
   {
    "name": "Energy relations: number of ATP molecules generated",
    "detail": "Respiration"
   },
   {
    "name": "Amphibolic pathways",
    "detail": "Respiration"
   },
   {
    "name": "Respiratory quotient",
    "detail": "Respiration"
   },
   {
    "name": "Seed germination",
    "detail": "Plant growth and development"
   },
   {
    "name": "Phases of plant growth and plant growth rate",
    "detail": "Plant growth and development"
   },
   {
    "name": "Conditions of growth",
    "detail": "Plant growth and development"
   },
   {
    "name": "Differentiation, dedifferentiation and redifferentiation",
    "detail": "Plant growth and development"
   },
   {
    "name": "Sequence of developmental processes in a plant cell",
    "detail": "Plant growth and development"
   },
   {
    "name": "Growth regulators: auxin",
    "detail": "Plant growth and development"
   },
   {
    "name": "Growth regulators: gibberellin",
    "detail": "Plant growth and development"
   },
   {
    "name": "Growth regulators: cytokinin",
    "detail": "Plant growth and development"
   },
   {
    "name": "Growth regulators: ethylene",
    "detail": "Plant growth and development"
   },
   {
    "name": "Growth regulators: ABA",
    "detail": "Plant growth and development"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 5,
  "unit_name": "Unit 5: Human Physiology",
  "topics": [
   {
    "name": "Respiratory organs in animals (recall only)",
    "detail": "Breathing and respiration"
   },
   {
    "name": "Respiratory system in humans",
    "detail": "Breathing and respiration"
   },
   {
    "name": "Mechanism of breathing and its regulation in humans",
    "detail": "Breathing and respiration"
   },
   {
    "name": "Exchange of gases",
    "detail": "Breathing and respiration"
   },
   {
    "name": "Transport of gases",
    "detail": "Breathing and respiration"
   },
   {
    "name": "Regulation of respiration",
    "detail": "Breathing and respiration"
   },
   {
    "name": "Respiratory volumes",
    "detail": "Breathing and respiration"
   },
   {
    "name": "Disorders related to respiration: asthma, emphysema and occupational respiratory disorders",
    "detail": "Breathing and respiration"
   },
   {
    "name": "Composition of blood",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Blood groups",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Coagulation of blood",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Composition of lymph and its function",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Human circulatory system: structure of human heart and blood vessels",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Cardiac cycle and cardiac output",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "ECG",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Double circulation",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Regulation of cardiac activity",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Disorders of circulatory system: hypertension, coronary artery disease, angina pectoris and heart failure",
    "detail": "Body fluids and circulation"
   },
   {
    "name": "Modes of excretion: ammonotelism, ureotelism and uricotelism",
    "detail": "Excretory products and their elimination"
   },
   {
    "name": "Human excretory system: structure and function",
    "detail": "Excretory products and their elimination"
   },
   {
    "name": "Urine formation",
    "detail": "Excretory products and their elimination"
   },
   {
    "name": "Osmoregulation",
    "detail": "Excretory products and their elimination"
   },
   {
    "name": "Regulation of kidney function: renin–angiotensin, atrial natriuretic factor, ADH and diabetes insipidus",
    "detail": "Excretory products and their elimination"
   },
   {
    "name": "Role of other organs in excretion",
    "detail": "Excretory products and their elimination"
   },
   {
    "name": "Excretory disorders: uraemia, renal failure, renal calculi and nephritis",
    "detail": "Excretory products and their elimination"
   },
   {
    "name": "Dialysis and artificial kidney",
    "detail": "Excretory products and their elimination"
   },
   {
    "name": "Types of movement: ciliary, flagellar and muscular",
    "detail": "Locomotion and movement"
   },
   {
    "name": "Skeletal muscle: contractile proteins and muscle contraction",
    "detail": "Locomotion and movement"
   },
   {
    "name": "Skeletal system and its functions",
    "detail": "Locomotion and movement"
   },
   {
    "name": "Joints",
    "detail": "Locomotion and movement"
   },
   {
    "name": "Disorders of muscular and skeletal system: myasthenia gravis, tetany, muscular dystrophy, arthritis, osteoporosis and gout",
    "detail": "Locomotion and movement"
   },
   {
    "name": "Neuron and nerves",
    "detail": "Neural control and coordination"
   },
   {
    "name": "Nervous system in humans: central nervous system",
    "detail": "Neural control and coordination"
   },
   {
    "name": "Nervous system in humans: peripheral nervous system",
    "detail": "Neural control and coordination"
   },
   {
    "name": "Nervous system in humans: visceral nervous system",
    "detail": "Neural control and coordination"
   },
   {
    "name": "Generation and conduction of nerve impulse",
    "detail": "Neural control and coordination"
   },
   {
    "name": "Endocrine glands and hormones",
    "detail": "Chemical coordination and regulation"
   },
   {
    "name": "Human endocrine system: hypothalamus and pituitary",
    "detail": "Chemical coordination and regulation"
   },
   {
    "name": "Human endocrine system: pineal, thyroid and parathyroid",
    "detail": "Chemical coordination and regulation"
   },
   {
    "name": "Human endocrine system: adrenal, pancreas and gonads",
    "detail": "Chemical coordination and regulation"
   },
   {
    "name": "Mechanism of hormone action (elementary idea)",
    "detail": "Chemical coordination and regulation"
   },
   {
    "name": "Role of hormones as messengers and regulators",
    "detail": "Chemical coordination and regulation"
   },
   {
    "name": "Hypo- and hyperactivity and related disorders: dwarfism, acromegaly, cretinism, goitre, exophthalmic goitre, diabetes and Addison's disease",
    "detail": "Chemical coordination and regulation"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 6,
  "unit_name": "Unit 6: Reproduction",
  "topics": [
   {
    "name": "Flower structure",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Development of male and female gametophytes",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Pollination: types, agencies and examples",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Outbreeding devices",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Pollen–pistil interaction",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Double fertilization",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Post-fertilization events: development of endosperm and embryo",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Development of seed and formation of fruit",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Special modes: apomixis, parthenocarpy and polyembryony",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Significance of seed and fruit formation",
    "detail": "Sexual reproduction in flowering plants"
   },
   {
    "name": "Male and female reproductive systems",
    "detail": "Human reproduction"
   },
   {
    "name": "Microscopic anatomy of testis and ovary",
    "detail": "Human reproduction"
   },
   {
    "name": "Gametogenesis: spermatogenesis and oogenesis",
    "detail": "Human reproduction"
   },
   {
    "name": "Menstrual cycle",
    "detail": "Human reproduction"
   },
   {
    "name": "Fertilisation",
    "detail": "Human reproduction"
   },
   {
    "name": "Embryo development up to blastocyst formation; implantation",
    "detail": "Human reproduction"
   },
   {
    "name": "Pregnancy and placenta formation (elementary idea)",
    "detail": "Human reproduction"
   },
   {
    "name": "Parturition (elementary idea)",
    "detail": "Human reproduction"
   },
   {
    "name": "Lactation (elementary idea)",
    "detail": "Human reproduction"
   },
   {
    "name": "Need for reproductive health and prevention of sexually transmitted diseases (STD)",
    "detail": "Reproductive health"
   },
   {
    "name": "Birth control: need and methods",
    "detail": "Reproductive health"
   },
   {
    "name": "Contraception and medical termination of pregnancy (MTP)",
    "detail": "Reproductive health"
   },
   {
    "name": "Amniocentesis",
    "detail": "Reproductive health"
   },
   {
    "name": "Infertility and assisted reproductive technologies: IVF, ZIFT and GIFT (elementary idea for general awareness)",
    "detail": "Reproductive health"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 7,
  "unit_name": "Unit 7: Genetics and Evolution",
  "topics": [
   {
    "name": "Mendelian inheritance",
    "detail": "Heredity and variation"
   },
   {
    "name": "Deviations from Mendelism: incomplete dominance",
    "detail": "Heredity and variation"
   },
   {
    "name": "Deviations from Mendelism: co-dominance",
    "detail": "Heredity and variation"
   },
   {
    "name": "Multiple alleles and inheritance of blood groups",
    "detail": "Heredity and variation"
   },
   {
    "name": "Pleiotropy",
    "detail": "Heredity and variation"
   },
   {
    "name": "Elementary idea of polygenic inheritance",
    "detail": "Heredity and variation"
   },
   {
    "name": "Chromosome theory of inheritance",
    "detail": "Heredity and variation"
   },
   {
    "name": "Chromosomes and genes",
    "detail": "Heredity and variation"
   },
   {
    "name": "Sex determination in humans, birds and honey bee",
    "detail": "Heredity and variation"
   },
   {
    "name": "Linkage and crossing over",
    "detail": "Heredity and variation"
   },
   {
    "name": "Sex-linked inheritance: haemophilia and colour blindness",
    "detail": "Heredity and variation"
   },
   {
    "name": "Mendelian disorders in humans: thalassemia",
    "detail": "Heredity and variation"
   },
   {
    "name": "Chromosomal disorders in humans: Down's syndrome, Turner's and Klinefelter's syndromes",
    "detail": "Heredity and variation"
   },
   {
    "name": "Search for genetic material and DNA as genetic material",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Structure of DNA and RNA",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "DNA packaging",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "DNA replication",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Central dogma",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Transcription",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Genetic code",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Translation",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Gene expression and regulation: lac operon",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Genome and Human Genome Project",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "DNA fingerprinting",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Protein biosynthesis",
    "detail": "Molecular basis of inheritance"
   },
   {
    "name": "Origin of life",
    "detail": "Evolution"
   },
   {
    "name": "Biological evolution and evidences from paleontology, comparative anatomy, embryology and molecular evidence",
    "detail": "Evolution"
   },
   {
    "name": "Darwin's contribution",
    "detail": "Evolution"
   },
   {
    "name": "Modern synthetic theory of evolution",
    "detail": "Evolution"
   },
   {
    "name": "Mechanism of evolution: variation (mutation and recombination) and natural selection with examples",
    "detail": "Evolution"
   },
   {
    "name": "Types of natural selection",
    "detail": "Evolution"
   },
   {
    "name": "Gene flow and genetic drift",
    "detail": "Evolution"
   },
   {
    "name": "Hardy–Weinberg's principle",
    "detail": "Evolution"
   },
   {
    "name": "Adaptive radiation",
    "detail": "Evolution"
   },
   {
    "name": "Human evolution",
    "detail": "Evolution"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 8,
  "unit_name": "Unit 8: Biology and Human Welfare",
  "topics": [
   {
    "name": "Health and disease; pathogens",
    "detail": "Health and disease"
   },
   {
    "name": "Parasites causing human diseases: malaria",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: filariasis",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: ascariasis",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: typhoid",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: pneumonia",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: common cold",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: amoebiasis",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: ringworm",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: dengue",
    "detail": "Health and disease"
   },
   {
    "name": "Human diseases: chikungunya",
    "detail": "Health and disease"
   },
   {
    "name": "Basic concepts of immunology; vaccines",
    "detail": "Health and disease"
   },
   {
    "name": "Cancer",
    "detail": "Health and disease"
   },
   {
    "name": "HIV and AIDS",
    "detail": "Health and disease"
   },
   {
    "name": "Adolescence; drug and alcohol abuse",
    "detail": "Health and disease"
   },
   {
    "name": "Tobacco abuse",
    "detail": "Health and disease"
   },
   {
    "name": "Microbes in household food processing",
    "detail": "Microbes in human welfare"
   },
   {
    "name": "Microbes in industrial production",
    "detail": "Microbes in human welfare"
   },
   {
    "name": "Microbes in sewage treatment",
    "detail": "Microbes in human welfare"
   },
   {
    "name": "Microbes in energy generation",
    "detail": "Microbes in human welfare"
   },
   {
    "name": "Microbes as biocontrol agents",
    "detail": "Microbes in human welfare"
   },
   {
    "name": "Microbes as biofertilizers",
    "detail": "Microbes in human welfare"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 9,
  "unit_name": "Unit 9: Biotechnology and Its Applications",
  "topics": [
   {
    "name": "Principles and process of biotechnology",
    "detail": "Principles and process of biotechnology"
   },
   {
    "name": "Genetic engineering (recombinant DNA technology)",
    "detail": "Principles and process of biotechnology"
   },
   {
    "name": "Human insulin and vaccine production",
    "detail": "Application of biotechnology in health and agriculture"
   },
   {
    "name": "Gene therapy",
    "detail": "Application of biotechnology in health and agriculture"
   },
   {
    "name": "Genetically modified organisms: Bt crops",
    "detail": "Application of biotechnology in health and agriculture"
   },
   {
    "name": "Transgenic animals",
    "detail": "Application of biotechnology in health and agriculture"
   },
   {
    "name": "Biosafety issues: biopiracy and patents",
    "detail": "Application of biotechnology in health and agriculture"
   }
  ]
 },
 {
  "subject": "Biology",
  "unit_order": 10,
  "unit_name": "Unit 10: Ecology and Environment",
  "topics": [
   {
    "name": "Population interactions: mutualism",
    "detail": "Organisms and environment"
   },
   {
    "name": "Population interactions: competition",
    "detail": "Organisms and environment"
   },
   {
    "name": "Population interactions: predation",
    "detail": "Organisms and environment"
   },
   {
    "name": "Population interactions: parasitism",
    "detail": "Organisms and environment"
   },
   {
    "name": "Population attributes: growth, birth rate and death rate, age distribution",
    "detail": "Organisms and environment"
   },
   {
    "name": "Ecosystem: patterns and components",
    "detail": "Ecosystem"
   },
   {
    "name": "Productivity and decomposition",
    "detail": "Ecosystem"
   },
   {
    "name": "Energy flow",
    "detail": "Ecosystem"
   },
   {
    "name": "Pyramids of number, biomass and energy",
    "detail": "Ecosystem"
   },
   {
    "name": "Concept of biodiversity",
    "detail": "Biodiversity and its conservation"
   },
   {
    "name": "Patterns of biodiversity",
    "detail": "Biodiversity and its conservation"
   },
   {
    "name": "Importance of biodiversity",
    "detail": "Biodiversity and its conservation"
   },
   {
    "name": "Loss of biodiversity",
    "detail": "Biodiversity and its conservation"
   },
   {
    "name": "Biodiversity conservation",
    "detail": "Biodiversity and its conservation"
   },
   {
    "name": "Hotspots, endangered organisms and extinction",
    "detail": "Biodiversity and its conservation"
   },
   {
    "name": "Red Data Book",
    "detail": "Biodiversity and its conservation"
   },
   {
    "name": "Biosphere reserves, national parks and sanctuaries",
    "detail": "Biodiversity and its conservation"
   },
   {
    "name": "Sacred groves",
    "detail": "Biodiversity and its conservation"
   }
  ]
 }
]$syllabus$::jsonb;
  v_removed int;
  v_added int;
  v_carried int;
begin
  drop table if exists _new_syllabus, _dupe_units, _target, _existing, _removed, _carry;

  create temp table _new_syllabus on commit drop as
  select
    u.value->>'subject'            as subject,
    (u.value->>'unit_order')::int  as unit_order,
    u.value->>'unit_name'          as unit_name,
    t.ord::int                     as topic_order,
    t.value->>'name'               as topic_name,
    t.value->>'detail'             as topic_detail
  from jsonb_array_elements(v_data) as u(value)
  cross join lateral jsonb_array_elements(u.value->'topics') with ordinality as t(value, ord);

  -- ---------- subjects ----------
  insert into public.subjects (name, order_index)
  values ('Physics', 1), ('Chemistry', 2), ('Biology', 3)
  on conflict (name) do nothing;

  -- ---------- collapse duplicate units (seed run more than once) ----------
  create temp table _dupe_units on commit drop as
  select id, keep_id
  from (
    select
      u.id,
      first_value(u.id) over w as keep_id,
      row_number() over w      as rn
    from public.syllabus_units u
    join public.subjects s on s.id = u.subject_id
    where s.name in ('Physics', 'Chemistry', 'Biology')
    window w as (partition by u.subject_id, u.order_index order by u.id)
  ) ranked
  where rn > 1;

  update public.tasks t set syllabus_unit_id = d.keep_id
  from _dupe_units d where t.syllabus_unit_id = d.id;

  update public.syllabus_chapters c set unit_id = d.keep_id
  from _dupe_units d where c.unit_id = d.id;

  delete from public.syllabus_units u using _dupe_units d where u.id = d.id;

  -- ---------- units ----------
  update public.syllabus_units u set name = n.unit_name
  from (select distinct subject, unit_order, unit_name from _new_syllabus) n
  join public.subjects s on s.name = n.subject
  where u.subject_id = s.id
    and u.order_index = n.unit_order
    and u.name is distinct from n.unit_name;

  insert into public.syllabus_units (subject_id, name, order_index)
  select s.id, n.unit_name, n.unit_order
  from (select distinct subject, unit_order, unit_name from _new_syllabus) n
  join public.subjects s on s.name = n.subject
  where not exists (
    select 1 from public.syllabus_units u
    where u.subject_id = s.id and u.order_index = n.unit_order
  );

  delete from public.syllabus_units u
  using public.subjects s
  where u.subject_id = s.id
    and s.name in ('Physics', 'Chemistry', 'Biology')
    and not exists (
      select 1 from _new_syllabus n
      where n.subject = s.name and n.unit_order = u.order_index
    );

  create temp table _target on commit drop as
  select u.id as unit_id, n.topic_order, n.topic_name, n.topic_detail
  from _new_syllabus n
  join public.subjects s on s.name = n.subject
  join public.syllabus_units u on u.subject_id = s.id and u.order_index = n.unit_order;

  -- ---------- what is there today ----------
  create temp table _existing on commit drop as
  select
    c.id, c.unit_id, c.name,
    row_number() over (partition by c.unit_id, c.name order by c.order_index, c.id) as copy_no
  from public.syllabus_chapters c
  where c.unit_id in (select unit_id from _target);

  -- rows that are not in the new syllabus, plus extra copies of rows that are
  create temp table _removed on commit drop as
  select e.id, e.unit_id, e.name
  from _existing e
  where e.copy_no > 1
     or not exists (
       select 1 from _target t
       where t.unit_id = e.unit_id and t.topic_name = e.name
     );

  -- a user who had completed every existing row of a unit keeps the whole unit completed
  create temp table _carry on commit drop as
  select p.user_id, e.unit_id, max(p.completed_at) as completed_at
  from _existing e
  join public.user_syllabus_progress p
    on p.chapter_id = e.id and p.status = 'Completed'
  group by p.user_id, e.unit_id
  having count(distinct e.name) = (
    select count(distinct e2.name) from _existing e2 where e2.unit_id = e.unit_id
  );

  -- progress ticked on an extra copy moves to the copy that stays
  insert into public.user_syllabus_progress (user_id, chapter_id, status, completed_at)
  select distinct on (p.user_id, k.id) p.user_id, k.id, p.status, p.completed_at
  from _removed r
  join _existing k on k.unit_id = r.unit_id and k.name = r.name and k.copy_no = 1 and k.id <> r.id
  join public.user_syllabus_progress p on p.chapter_id = r.id
  where exists (
    select 1 from _target t where t.unit_id = k.unit_id and t.topic_name = k.name
  )
  order by p.user_id, k.id, (p.status = 'Completed') desc
  on conflict (user_id, chapter_id) do nothing;

  -- ---------- topics ----------
  delete from public.syllabus_chapters c using _removed r where c.id = r.id;
  get diagnostics v_removed = row_count;

  update public.syllabus_chapters c
  set order_index = t.topic_order, detail = t.topic_detail
  from _target t
  where t.unit_id = c.unit_id
    and t.topic_name = c.name
    and (c.order_index is distinct from t.topic_order or c.detail is distinct from t.topic_detail);

  insert into public.syllabus_chapters (unit_id, name, detail, order_index)
  select t.unit_id, t.topic_name, t.topic_detail, t.topic_order
  from _target t
  where not exists (
    select 1 from public.syllabus_chapters c
    where c.unit_id = t.unit_id and c.name = t.topic_name
  );
  get diagnostics v_added = row_count;

  insert into public.user_syllabus_progress (user_id, chapter_id, status, completed_at)
  select cr.user_id, c.id, 'Completed', coalesce(cr.completed_at, now())
  from _carry cr
  join public.syllabus_chapters c on c.unit_id = cr.unit_id
  on conflict (user_id, chapter_id) do nothing;
  get diagnostics v_carried = row_count;

  raise notice 'Detailed syllabus applied: % old rows removed, % topics added, % progress rows carried over.',
    v_removed, v_added, v_carried;
end
$migration$;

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
