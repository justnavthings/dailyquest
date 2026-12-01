"use client";

import { AppShell } from "@/components/layout/app-shell";
import { ProgressSkeleton } from "@/components/skeletons/page-skeletons";
import { EmptyState } from "@/components/ui/empty-state";
import { useInitData } from "@/store/use-init-data";
import { useStudyStore } from "@/store/study-store";
import { useSyllabusStore } from "@/store/syllabus-store";
import type { Subject } from "@/types/database";

const SUBJECTS: Subject[] = ["Physics", "Chemistry", "Biology"];

function Bar({ label, percent }: { label: string; percent: number }) {
  return (
    <div className="mb-6">
      <div className="flex items-center justify-between mb-2">
        <span className="text-label-caps uppercase">{label}</span>
        <span className="text-label-caps uppercase text-ink-muted">{percent}%</span>
      </div>
      <div className="h-3 bg-surface-container-high w-full">
        <div className="h-full bg-accent transition-all" style={{ width: `${percent}%` }} />
      </div>
    </div>
  );
}

export default function ProgressPage() {
  const { loading, error, retry } = useInitData({ study: true, syllabus: true });
  const tasks = useStudyStore((s) => s.tasks);
  const days = useStudyStore((s) => s.days);
  const subjectProgress = useStudyStore((s) => s.subjectProgress);
  const totalPercent = useSyllabusStore((s) => s.totalPercent());
  const subjects = useSyllabusStore((s) => s.subjects);
  const subjectPercent = useSyllabusStore((s) => s.subjectPercent);

  if (loading) {
    return (
      <AppShell>
        <ProgressSkeleton />
      </AppShell>
    );
  }

  if (error) {
    return (
      <AppShell>
        <EmptyState
          title={"COULDN'T\nLOAD."}
          subtitle={"Check your connection\nand try again."}
          actionLabel="Try Again"
          onAction={retry}
        />
      </AppShell>
    );
  }

  const completed = tasks.filter((t) => t.is_completed).length;
  const incomplete = tasks.length - completed;
  const completedDays = days.filter((d) => {
    const dTasks = tasks.filter((t) => t.study_day_id === d.id);
    return dTasks.length > 0 && dTasks.every((t) => t.is_completed);
  }).length;

  return (
    <AppShell>
      <div className="px-6 md:px-edge py-10 md:py-16 max-w-4xl mx-auto">
        <h1 className="text-display-xl leading-none mb-16">
          YOUR
          <br />
          PROGRESS.
        </h1>

        <div className="grid grid-cols-2 md:grid-cols-4 gap-8 mb-20 editorial-rule border-t pt-10">
          <div>
            <p className="text-numeric-display text-5xl">{tasks.length}</p>
            <p className="text-label-caps uppercase text-ink-muted mt-2">Total Tasks</p>
          </div>
          <div>
            <p className="text-numeric-display text-5xl">{completed}</p>
            <p className="text-label-caps uppercase text-ink-muted mt-2">Tasks Completed</p>
          </div>
          <div>
            <p className="text-numeric-display text-5xl">{incomplete}</p>
            <p className="text-label-caps uppercase text-ink-muted mt-2">Incomplete</p>
          </div>
          <div>
            <p className="text-numeric-display text-5xl">{completedDays}</p>
            <p className="text-label-caps uppercase text-ink-muted mt-2">Days Completed</p>
          </div>
        </div>

        <section className="mb-16">
          <h2 className="text-headline-md mb-8">TASK PROGRESS BY SUBJECT</h2>
          {SUBJECTS.map((s) => (
            <Bar key={s} label={s} percent={subjectProgress(s)} />
          ))}
        </section>

        <section>
          <div className="flex items-baseline justify-between mb-8">
            <h2 className="text-headline-md">SYLLABUS PROGRESS</h2>
            <span className="text-numeric-display text-3xl">{totalPercent}%</span>
          </div>
          {subjects.map((s) => (
            <Bar key={s.id} label={s.name} percent={subjectPercent(s.id)} />
          ))}
        </section>
      </div>
    </AppShell>
  );
}
