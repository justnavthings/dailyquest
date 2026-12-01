import { Skeleton, SkeletonLabel, SkeletonRegion } from "@/components/ui/skeleton";

// Each skeleton mirrors the container, spacing and static headings of its page,
// so the real content drops into the same place with no layout shift.

const TITLE_WIDTHS = ["w-2/3", "w-1/2", "w-3/5", "w-2/5"];

export function TaskRowsSkeleton({ rows = 3 }: { rows?: number }) {
  return (
    <>
      {Array.from({ length: rows }, (_, i) => (
        <div key={i} className="editorial-rule border-b py-4">
          <div className="flex items-start gap-4">
            <div className="pt-1">
              <Skeleton className="w-5 h-5" />
            </div>
            <div className="flex-1 min-w-0">
              <Skeleton className={`h-5 my-1 ${TITLE_WIDTHS[i % TITLE_WIDTHS.length]}`} />
              <div className="flex flex-wrap gap-2 mt-1.5">
                <Skeleton className="h-[21px] w-16" />
                <Skeleton className="h-[21px] w-14" />
                <Skeleton className="h-[21px] w-12" />
              </div>
            </div>
          </div>
        </div>
      ))}
    </>
  );
}

export function AddTaskPanelSkeleton() {
  return (
    <SkeletonRegion label="Loading task form" className="border border-outline p-6 space-y-5">
      <div>
        <SkeletonLabel className="w-20" />
        <Skeleton className="h-7 w-full mt-2" />
      </div>
      <div className="grid grid-cols-3 gap-4">
        {[0, 1, 2].map((i) => (
          <div key={i}>
            <SkeletonLabel className="w-14" />
            <Skeleton className="h-6 w-full mt-2" />
          </div>
        ))}
      </div>
      <Skeleton className="h-10 w-28" />
    </SkeletonRegion>
  );
}

export function DashboardSkeleton() {
  return (
    <SkeletonRegion label="Loading dashboard" className="px-6 md:px-edge py-10 md:py-16 max-w-6xl mx-auto">
      <div className="mb-2">
        <SkeletonLabel className="w-44" />
      </div>
      <h1 className="text-display-xl mb-2">
        DAILY
        <br />
        QUEST
      </h1>
      <p className="text-headline-md leading-none mt-6 mb-12">
        YOUR
        <br />
        PREPARATION
        <br />
        SYSTEM.
      </p>

      <div className="grid md:grid-cols-3 gap-8 md:gap-12 editorial-rule border-t pt-10">
        <div>
          <p className="text-label-caps uppercase text-ink-muted mb-2">Current Day</p>
          <Skeleton className="h-12 w-44" />
          <div className="mt-4 space-y-1">
            <SkeletonLabel className="w-40" />
            <SkeletonLabel className="w-32" />
            <SkeletonLabel className="w-28" />
          </div>
          <div className="mt-6">
            <SkeletonLabel className="w-28" />
          </div>
        </div>

        <div>
          <p className="text-label-caps uppercase text-ink-muted mb-2">Overall Progress</p>
          <Skeleton className="h-[4.5rem] w-40" />
          <div className="mt-2">
            <SkeletonLabel className="w-32" />
          </div>
        </div>

        <div>
          <p className="text-label-caps uppercase text-ink-muted mb-2">Current Streak</p>
          <Skeleton className="h-[4.5rem] w-44" />
          <div className="mt-2">
            <SkeletonLabel className="w-40" />
          </div>
        </div>
      </div>
    </SkeletonRegion>
  );
}

export function TodaySkeleton() {
  return (
    <SkeletonRegion label="Loading today" className="px-6 md:px-edge py-10 md:py-16 max-w-3xl mx-auto">
      <div className="mb-2">
        <SkeletonLabel className="w-28" />
      </div>
      <h1 className="text-display-xl leading-none">
        DAY
        <br />
        <Skeleton inline className="h-[0.74em] w-[1.15em] align-baseline" />
      </h1>
      <p className="text-headline-md mt-8 mb-10">
        WHAT&apos;S THE
        <br />
        MISSION?
      </p>

      <div className="mb-8 editorial-rule border-t">
        <TaskRowsSkeleton rows={3} />
      </div>
      <Skeleton className="mb-16 h-[42px] w-32" />

      <div className="editorial-rule border-t pt-10">
        <h2 className="text-label-caps uppercase text-ink-muted mb-4">Today&apos;s Log</h2>
        <Skeleton className="h-[106px] w-full" />
      </div>
    </SkeletonRegion>
  );
}

export function DaysSkeleton() {
  return (
    <SkeletonRegion
      label="Loading study days"
      className="px-6 md:px-edge py-10 md:py-16 max-w-6xl mx-auto grid md:grid-cols-[280px_1fr] gap-12"
    >
      <div>
        <h1 className="text-headline-md mb-6">STUDY DAYS</h1>
        <Skeleton className="w-full mb-6 h-[42px]" />
        <div className="editorial-rule border-t">
          {Array.from({ length: 5 }, (_, i) => (
            <div key={i} className="editorial-rule border-b py-4 flex items-baseline justify-between">
              <Skeleton className="h-6 my-1 w-28" />
              <Skeleton className="h-2.5 w-8" />
            </div>
          ))}
        </div>
      </div>

      <div>
        <div className="mb-2">
          <SkeletonLabel className="w-28" />
        </div>
        <h2 className="text-display-xl leading-none mb-8">
          DAY <Skeleton inline className="h-[0.74em] w-[1.15em] align-baseline" />
        </h2>
        <div className="editorial-rule border-t mb-8">
          <TaskRowsSkeleton rows={3} />
        </div>
        <Skeleton className="h-[42px] w-32" />
      </div>
    </SkeletonRegion>
  );
}

const UNIT_WIDTHS = ["w-1/2", "w-2/5", "w-3/5", "w-1/3", "w-[45%]", "w-[55%]"];

function SubjectSkeleton({ index, rows }: { index: number; rows: number }) {
  return (
    <section className="mb-16">
      <div className="flex items-end justify-between mb-6">
        <div>
          <p className="text-label-caps uppercase text-ink-muted mb-1">{String(index).padStart(2, "0")}</p>
          <Skeleton className="text-headline-lg h-[0.86em] w-[5.5em] max-w-full" />
        </div>
        <div className="text-right">
          <Skeleton className="h-9 w-16 ml-auto" />
          <p className="text-label-caps uppercase text-ink-muted">Complete</p>
        </div>
      </div>
      <div className="mb-4 h-6 flex items-center">
        <Skeleton className="h-2.5 w-32" />
      </div>
      <div className="editorial-rule border-t">
        {Array.from({ length: rows }, (_, i) => (
          <div key={i} className="editorial-rule border-b py-4">
            <div className="flex items-center justify-between gap-4">
              <Skeleton className={`h-4 my-1 ${UNIT_WIDTHS[i % UNIT_WIDTHS.length]}`} />
              <Skeleton className="h-2.5 w-24 shrink-0" />
            </div>
          </div>
        ))}
      </div>
    </section>
  );
}

export function SyllabusSkeleton() {
  return (
    <SkeletonRegion label="Loading syllabus" className="px-6 md:px-edge py-10 md:py-16 max-w-4xl mx-auto">
      <div className="flex items-end justify-between mb-10 flex-wrap gap-6">
        <h1 className="text-display-xl leading-none">
          FULL
          <br />
          SYLLABUS
        </h1>
        <div className="text-right">
          <Skeleton className="h-12 w-24 ml-auto" />
          <p className="text-label-caps uppercase text-ink-muted">Total Complete</p>
        </div>
      </div>

      <div className="w-full border border-outline px-4 py-4 mb-12 text-label-caps uppercase text-ink-muted">
        SEARCH THE SYLLABUS
      </div>

      <SubjectSkeleton index={1} rows={8} />
      <SubjectSkeleton index={2} rows={6} />
      <SubjectSkeleton index={3} rows={4} />
    </SkeletonRegion>
  );
}

function BarSkeleton({ label }: { label?: string }) {
  return (
    <div className="mb-6">
      <div className="flex items-center justify-between mb-2">
        {label ? <span className="text-label-caps uppercase">{label}</span> : <SkeletonLabel className="w-20" />}
        <SkeletonLabel className="w-8" />
      </div>
      <Skeleton className="h-3 w-full" />
    </div>
  );
}

export function ProgressSkeleton() {
  return (
    <SkeletonRegion label="Loading progress" className="px-6 md:px-edge py-10 md:py-16 max-w-4xl mx-auto">
      <h1 className="text-display-xl leading-none mb-16">
        YOUR
        <br />
        PROGRESS.
      </h1>

      <div className="grid grid-cols-2 md:grid-cols-4 gap-8 mb-20 editorial-rule border-t pt-10">
        {["Total Tasks", "Tasks Completed", "Incomplete", "Days Completed"].map((label) => (
          <div key={label}>
            <Skeleton className="h-12 w-16" />
            <p className="text-label-caps uppercase text-ink-muted mt-2">{label}</p>
          </div>
        ))}
      </div>

      <section className="mb-16">
        <h2 className="text-headline-md mb-8">TASK PROGRESS BY SUBJECT</h2>
        <BarSkeleton label="Physics" />
        <BarSkeleton label="Chemistry" />
        <BarSkeleton label="Biology" />
      </section>

      <section>
        <div className="flex items-baseline justify-between mb-8">
          <h2 className="text-headline-md">SYLLABUS PROGRESS</h2>
          <Skeleton className="h-[30px] w-16" />
        </div>
        <BarSkeleton />
        <BarSkeleton />
        <BarSkeleton />
      </section>
    </SkeletonRegion>
  );
}

export function ProfileSkeleton() {
  return (
    <SkeletonRegion label="Loading profile" className="px-6 md:px-edge py-10 md:py-16 max-w-2xl mx-auto">
      <h1 className="text-display-xl leading-none mb-16">PROFILE</h1>

      <div className="editorial-rule border-t pt-10 mb-10">
        <p className="text-label-caps uppercase text-ink-muted mb-2">Display Name</p>
        <div className="border-b border-outline pb-3 mb-4">
          <Skeleton className="h-5 my-1 w-48" />
        </div>
        <SkeletonLabel className="w-28" />
      </div>

      <div className="editorial-rule border-t pt-10 mb-10">
        <p className="text-label-caps uppercase text-ink-muted mb-2">Email</p>
        <Skeleton className="h-5 my-1 w-64 max-w-full" />
      </div>

      <div className="editorial-rule border-t pt-10 mb-10">
        <p className="text-label-caps uppercase text-ink-muted mb-4">Theme</p>
        <div className="flex gap-4">
          <Skeleton className="h-[42px] w-24" />
          <Skeleton className="h-[42px] w-24" />
        </div>
      </div>

      <div className="editorial-rule border-t pt-10">
        <SkeletonLabel className="w-16" />
      </div>
    </SkeletonRegion>
  );
}
