"use client";

import { useState } from "react";
import dynamic from "next/dynamic";
import { AppShell } from "@/components/layout/app-shell";
import { EmptyState } from "@/components/ui/empty-state";
import { TaskItem } from "@/components/tasks/task-item";
import { AddTaskPanelSkeleton, TodaySkeleton } from "@/components/skeletons/page-skeletons";
import { useInitData } from "@/store/use-init-data";
import { useStudyStore } from "@/store/study-store";

// The task form is only needed after "+ Add Task" is pressed, so it ships in its own chunk.
const AddTaskPanel = dynamic(
  () => import("@/components/tasks/add-task-panel").then((m) => m.AddTaskPanel),
  { ssr: false, loading: () => <AddTaskPanelSkeleton /> }
);

export default function TodayPage() {
  const { loading, error, retry } = useInitData({ study: true });
  const days = useStudyStore((s) => s.days);
  const tasks = useStudyStore((s) => s.tasks);
  const logs = useStudyStore((s) => s.logs);
  const addLog = useStudyStore((s) => s.addLog);
  const createNextDay = useStudyStore((s) => s.createNextDay);
  const dayProgress = useStudyStore((s) => s.dayProgress);
  const [showAdd, setShowAdd] = useState(false);
  const [logText, setLogText] = useState("");

  const lastDay = days[days.length - 1];
  const dayTasks = lastDay ? tasks.filter((t) => t.study_day_id === lastDay.id) : [];
  const dayLogs = lastDay ? logs.filter((l) => l.study_day_id === lastDay.id) : [];

  if (loading) {
    return (
      <AppShell>
        <TodaySkeleton />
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

  if (!lastDay) {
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

  const submitLog = (e: React.FormEvent) => {
    e.preventDefault();
    if (!logText.trim()) return;
    addLog({ study_day_id: lastDay.id, description: logText.trim() });
    setLogText("");
  };

  return (
    <AppShell>
      <div className="px-6 md:px-edge py-10 md:py-16 max-w-3xl mx-auto">
        <p className="text-label-caps uppercase text-ink-muted mb-2">
          {dayProgress(lastDay.id)}% complete
        </p>
        <h1 className="text-display-xl leading-none">
          DAY
          <br />
          {String(lastDay.day_number).padStart(2, "0")}
        </h1>
        <p className="text-headline-md mt-8 mb-10">
          WHAT&apos;S THE
          <br />
          MISSION?
        </p>

        {dayTasks.length === 0 ? (
          <EmptyState
            title={"NO\nMISSION."}
            subtitle=""
            actionLabel="Add Your First Task"
            onAction={() => setShowAdd(true)}
          />
        ) : (
          <div className="mb-8 editorial-rule border-t">
            {dayTasks.map((t) => (
              <TaskItem key={t.id} task={t} />
            ))}
          </div>
        )}

        {showAdd ? (
          <div className="mb-16">
            <AddTaskPanel dayId={lastDay.id} onDone={() => setShowAdd(false)} />
          </div>
        ) : (
          dayTasks.length > 0 && (
            <button
              onClick={() => setShowAdd(true)}
              className="mb-16 text-label-caps uppercase text-accent border border-accent px-6 py-3 hover:bg-accent hover:text-on-accent transition-colors"
            >
              + Add Task
            </button>
          )
        )}

        <div className="editorial-rule border-t pt-10">
          <h2 className="text-label-caps uppercase text-ink-muted mb-4">Today&apos;s Log</h2>
          <form onSubmit={submitLog} className="mb-6">
            <textarea
              value={logText}
              onChange={(e) => setLogText(e.target.value)}
              placeholder="What did you study today?"
              rows={3}
              className="w-full bg-transparent border border-outline p-4 outline-none focus:border-accent resize-none"
            />
            <button
              type="submit"
              className="mt-3 text-label-caps uppercase text-accent"
            >
              + Log Activity
            </button>
          </form>
          <div className="space-y-4">
            {dayLogs.map((l) => (
              <div key={l.id} className="editorial-rule border-t pt-4">
                <p className="text-sm">{l.description}</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </AppShell>
  );
}
