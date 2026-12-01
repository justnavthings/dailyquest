# DAILY QUEST
A dynamic study-tracking and daily-planning platform for DAILY aspirants — editorial "Kinetic Ledger"
design system, unlimited study days, tasks + subtasks, full DAILY 2026 syllabus tracking, and
real-time progress, built on Next.js 15 + Supabase.

## 1. Create your Supabase project

1. Go to [supabase.com](https://supabase.com) → New Project.
2. In **Project Settings → API**, copy the **Project URL** and **anon public key**.
3. In **Authentication → Providers**, enable **Email** (on by default) and, if you want Google
   sign-in, enable **Google** and add your OAuth client ID/secret there. Set the redirect URL to:
   `https://YOUR-PROJECT-REF.supabase.co/auth/v1/callback`
4. In **Authentication → URL Configuration**, add your app URL (e.g. `http://localhost:3000` for
   dev, plus your Vercel URL later) to **Redirect URLs**.

## 2. Run the database migrations

Open the Supabase **SQL Editor** and run, in order:

1. `supabase/migrations/0001_schema.sql` — tables, RLS policies, triggers.
2. `supabase/migrations/0002_seed_syllabus.sql` — the original coarse syllabus seed (one row per
   unit paragraph). Optional on a brand-new project; 0003 works without it.
3. `supabase/migrations/0003_detailed_syllabus.sql` — the detailed NEET (UG) 2025 syllabus:
   50 units, 772 topic-level rows (Physics 270 / Chemistry 264 / Biology 238). Safe to re-run.
   If you had ticked every row of a unit under the old seed, that whole unit stays completed.

4. `supabase/migrations/0004_api_grants.sql` — explicit table grants for the API role.

Brand-new project? Paste `supabase/setup_new_project.sql` once instead (0001 + 0003 + 0004).

(If you have the Supabase CLI linked instead, `supabase db push` runs them all automatically.)

## 3. Configure environment variables

```bash
cp .env.local.example .env.local
```

Fill in:

```
NEXT_PUBLIC_SUPABASE_URL=https://YOUR-PROJECT-REF.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

## 4. Install and run

```bash
npm install
npm run dev
```

Visit `http://localhost:3000` → you'll land on `/login`. Create an account (email/password or
Google), and you'll be redirected to your personal dashboard.

## 5. Deploy

Push this repo to GitHub, import it into [Vercel](https://vercel.com/new), and add the two
`NEXT_PUBLIC_SUPABASE_*` env vars in the Vercel project settings. Also add your production URL to
Supabase's Redirect URLs list (step 1.4).

## What's implemented

- **Auth**: email/password + Google sign-in, persistent sessions via middleware, per-user data via RLS.
- **Study days**: unlimited creation (`+ Create Next Day` auto-increments), each with its own tasks.
- **Tasks & subtasks**: add tasks (subject/priority/type), checkbox completion, subtasks that
  auto-complete their parent task when all are done, all writes go straight to Supabase — no
  manual refresh needed.
- **Daily log**: free-text "what did you actually study" entries per day.
- **Full syllabus**: Physics/Chemistry/Biology → units → topics, from the NMC NEET (UG) 2025
  notice, expand/collapse per subject and per unit, checkbox-per-topic, live search (matches
  unit names, topic names and the topic's section, e.g. "photosynthesis").
- **Loading**: skeleton screens per page, data fetched once per session and only for the page
  that needs it (the syllabus is not downloaded until you open Syllabus or Progress), the task
  form is code-split, and a retry screen appears if the backend can't be reached.
- **Progress**: task counts, per-subject task completion, per-subject and total syllabus completion,
  streak tracking.
- **Dark mode**: two intentionally-designed palettes (not an inversion), persisted to your account.
- **Responsive**: desktop top nav, mobile bottom nav, single-column mobile layouts throughout.

## What to extend next

- Syllabus→task linking UI ("link this task to Physics → Mechanics → Kinematics") — the DB columns
  (`tasks.syllabus_unit_id` / `syllabus_chapter_id`) and the "mark linked chapter complete" schema
  are already there; only the picker UI in `AddTaskPanel` is left to wire up.
- Editable task status beyond the quick checkbox (Not Started / In Progress / Partially Completed) —
  `setTaskStatus` already exists in the store; add a small status menu to `TaskItem`.
- Syllabus status filters (All / Completed / In Progress / Not Started) alongside the existing search.
- Recharts-based visuals on the Progress page (the library is already a dependency).

## Notes on the syllabus data

`supabase/syllabus_structured.json` is the source of truth. It was transcribed from the text layer
of the NMC/UGMEB notice dated 14-12-2024 ("Syllabus for NEET UG 2025"), split into one row per
topic, with obvious typos in the notice corrected (e.g. "morror formula", "Modem periodic law").
Each topic's section heading is stored in `syllabus_chapters.detail`.

To change the syllabus, edit the JSON and regenerate the migration:

```bash
node supabase/generate-syllabus-migration.mjs
```

then run `0003_detailed_syllabus.sql` again. Topics are matched by name inside their unit, so
progress on topics you did not rename is kept.
