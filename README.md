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
2. `supabase/migrations/0002_seed_syllabus.sql` — inserts the full DAILY 2026 syllabus
   (Physics/Chemistry/Biology → units → chapters), parsed from the syllabus PDF you provided.

(If you have the Supabase CLI linked instead, `supabase db push` runs both automatically.)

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
- **Full syllabus**: Physics/Chemistry/Biology → units → chapters, seeded from your DAILY 2026 PDF,
  expand/collapse per subject and per unit, checkbox-per-chapter, live search.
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

The syllabus PDF you uploaded was scanned/vector text with no extractable text layer, so it was
OCR'd page by page and parsed into units/chapters preserving the source wording. Spot-check
`supabase/migrations/0002_seed_syllabus.sql` against the PDF for OCR misreads (a handful of
special characters/ligatures can slip through OCR) before you rely on it for exam prep.
