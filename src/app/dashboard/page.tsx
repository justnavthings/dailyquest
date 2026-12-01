"use client";

import Link from "next/link";
import { AppShell } from "@/components/layout/app-shell";
import { DashboardSkeleton } from "@/components/skeletons/page-skeletons";
import { EmptyState } from "@/components/ui/empty-state";
import { useInitData } from "@/store/use-init-data";
import { useStudyStore } from "@/store/study-store";

export default function DashboardPage() {
  const { profile, loading, error, retry } = useInitData({ study: true });
  const days = useStudyStore((s) => s.days);
  const tasks = useStudyStore((s) => s.tasks);
  const overallProgress = useStudyStore((s) => s.overallProgress);
  const dayProgress = useStudyStore((s) => s.dayProgress);
  const currentStreak = useStudyStore((s) => s.currentStreak);
  const createNextDay = useStudyStore((s) => s.createNextDay);

  const lastDay = days[days.length - 1];
  const todaysTasks = lastDay ? tasks.filter((t) => t.study_day_id === lastDay.id) : [];

  if (loading) {
    return (
      <AppShell>
        <DashboardSkeleton />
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

  return (
    <AppShell>
      <div className="px-6 md:px-edge py-10 md:py-16 max-w-6xl mx-auto">
        <p className="text-label-caps uppercase text-ink-muted mb-2">
          {profile?.display_name ? `Welcome back, ${profile.display_name}` : "Welcome back"}
        </p>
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

        {!lastDay ? (
          <button
            onClick={() => createNextDay()}
            className="bg-accent text-on-accent px-8 py-4 text-label-caps uppercase tracking-widest hover:opacity-90"
          >
            + Create Day 01
          </button>
        ) : (
          <div className="grid md:grid-cols-3 gap-8 md:gap-12 editorial-rule border-t pt-10">
            <div>
              <p className="text-label-caps uppercase text-ink-muted mb-2">Current Day</p>
              <p className="text-numeric-display text-5xl">DAY {String(lastDay.day_number).padStart(2, "0")}</p>
              <div className="mt-4 space-y-1 text-label-caps uppercase text-ink-muted">
                <p>Total Study Days: {String(days.length).padStart(2, "0")}</p>
                <p>Tasks Today: {String(todaysTasks.length).padStart(2, "0")}</p>
                <p>Completed: {String(todaysTasks.filter((t) => t.is_completed).length).padStart(2, "0")}</p>
              </div>
              <Link href="/today" className="inline-block mt-6 text-label-caps uppercase text-accent">
                Go To Today →
              </Link>
            </div>

            <div>
              <p className="text-label-caps uppercase text-ink-muted mb-2">Overall Progress</p>
              <p className="text-display-xl text-7xl">{overallProgress()}%</p>
              <p className="text-label-caps uppercase text-ink-muted mt-2">Across All Tasks</p>
            </div>

            <div>
              <p className="text-label-caps uppercase text-ink-muted mb-2">Current Streak</p>
              <p className="text-display-xl text-7xl">
                {String(currentStreak()).padStart(2, "0")}
                <span className="text-headline-md align-top ml-2">Days</span>
              </p>
              <p className="text-label-caps uppercase text-ink-muted mt-2">
                Day {lastDay.day_number} completion: {dayProgress(lastDay.id)}%
              </p>
            </div>
          </div>
        )}
      </div>
    </AppShell>
  );
}
