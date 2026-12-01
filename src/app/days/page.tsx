"use client";

import { useState } from "react";
import dynamic from "next/dynamic";
import { AppShell } from "@/components/layout/app-shell";
import { EmptyState } from "@/components/ui/empty-state";
import { TaskItem } from "@/components/tasks/task-item";
import { AddTaskPanelSkeleton, DaysSkeleton } from "@/components/skeletons/page-skeletons";
import { useInitData } from "@/store/use-init-data";
import { useStudyStore } from "@/store/study-store";

// The task form is only needed after "+ Add Task" is pressed, so it ships in its own chunk.
const AddTaskPanel = dynamic(
  () => import("@/components/tasks/add-task-panel").then((m) => m.AddTaskPanel),
  { ssr: false, loading: () => <AddTaskPanelSkeleton /> }
);

export default function DaysPage() {
  const { loading, error, retry } = useInitData({ study: true });
  const days = useStudyStore((s) => s.days);
  const tasks = useStudyStore((s) => s.tasks);
  const activeDayId = useStudyStore((s) => s.activeDayId);
  const setActiveDay = useStudyStore((s) => s.setActiveDay);
  const createNextDay = useStudyStore((s) => s.createNextDay);
  const dayProgress = useStudyStore((s) => s.dayProgress);
  const [showAdd, setShowAdd] = useState(false);

  if (loading) {
    return (
      <AppShell>
        <DaysSkeleton />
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

  if (!days.length) {
    return (
      <AppShell>
        <EmptyState
          title={"NO DAYS\nYET."}
          subtitle={"START\nSOMEWHERE."}
          actionLabel="Create Day 01"
          onAction={() => createNextDay()}
        />
      </AppShell>
    );
  }

  const sorted = [...days].sort((a, b) => b.day_number - a.day_number);
  const active = days.find((d) => d.id === activeDayId) ?? days[days.length - 1];
  const activeTasks = tasks.filter((t) => t.study_day_id === active.id);

  return (
    <AppShell>
      <div className="px-6 md:px-edge py-10 md:py-16 max-w-6xl mx-auto grid md:grid-cols-[280px_1fr] gap-12">
        {/* Day list */}
        <div>
          <h1 className="text-headline-md mb-6">STUDY DAYS</h1>
          <button
            onClick={() => createNextDay()}
            className="w-full mb-6 border border-accent text-accent text-label-caps uppercase py-3 hover:bg-accent hover:text-on-accent transition-colors"
          >
            + Create Next Day
          </button>
          <div className="editorial-rule border-t">
            {sorted.map((d) => (
              <button
                key={d.id}
                onClick={() => setActiveDay(d.id)}
                className={`w-full text-left editorial-rule border-b py-4 flex items-baseline justify-between transition-colors ${
                  d.id === active.id ? "text-accent" : "hover:opacity-70"
                }`}
              >
                <span className="text-2xl font-black tracking-tightest">
                  DAY {String(d.day_number).padStart(2, "0")}
                </span>
                <span className="text-label-caps uppercase text-ink-muted">{dayProgress(d.id)}%</span>
              </button>
            ))}
          </div>
        </div>

        {/* Active day detail */}
        <div>
          <p className="text-label-caps uppercase text-ink-muted mb-2">{dayProgress(active.id)}% complete</p>
          <h2 className="text-display-xl leading-none mb-8">
            DAY {String(active.day_number).padStart(2, "0")}
          </h2>

          {activeTasks.length === 0 ? (
            <p className="text-ink-muted text-label-caps uppercase mb-8">No tasks yet for this day.</p>
          ) : (
            <div className="editorial-rule border-t mb-8">
              {activeTasks.map((t) => (
                <TaskItem key={t.id} task={t} />
              ))}
            </div>
          )}

          {showAdd ? (
            <AddTaskPanel dayId={active.id} onDone={() => setShowAdd(false)} />
          ) : (
            <button
              onClick={() => setShowAdd(true)}
              className="text-label-caps uppercase text-accent border border-accent px-6 py-3 hover:bg-accent hover:text-on-accent transition-colors"
            >
              + Add Task
            </button>
          )}
        </div>
      </div>
    </AppShell>
  );
}
