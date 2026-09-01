"use client";

import { useState } from "react";
import { AppShell } from "@/components/layout/app-shell";
import { SubjectSection } from "@/components/syllabus/subject-section";
import { useInitData } from "@/store/use-init-data";
import { useSyllabusStore } from "@/store/syllabus-store";

export default function SyllabusPage() {
  const { loading } = useInitData();
  const subjects = useSyllabusStore((s) => s.subjects);
  const totalPercent = useSyllabusStore((s) => s.totalPercent);
  const [search, setSearch] = useState("");

  if (loading) {
    return (
      <AppShell>
        <div className="px-6 md:px-edge py-16 text-label-caps uppercase text-ink-muted">Loading…</div>
      </AppShell>
    );
  }

  return (
    <AppShell>
      <div className="px-6 md:px-edge py-10 md:py-16 max-w-4xl mx-auto">
        <div className="flex items-end justify-between mb-10 flex-wrap gap-6">
          <h1 className="text-display-xl leading-none">
            FULL
            <br />
            SYLLABUS
          </h1>
          <div className="text-right">
            <p className="text-numeric-display text-5xl">{totalPercent()}%</p>
            <p className="text-label-caps uppercase text-ink-muted">Total Complete</p>
          </div>
        </div>

        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="SEARCH THE SYLLABUS"
          className="w-full bg-transparent border border-outline px-4 py-4 mb-12 text-label-caps uppercase outline-none focus:border-accent placeholder:text-ink-muted"
        />

        {subjects.map((s, i) => (
          <SubjectSection key={s.id} subject={s} index={i + 1} searchTerm={search} />
        ))}
      </div>
    </AppShell>
  );
}
