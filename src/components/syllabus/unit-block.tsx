"use client";

import { useState } from "react";
import { ChapterRow } from "@/components/syllabus/chapter-row";
import { useSyllabusStore } from "@/store/syllabus-store";
import type { SyllabusUnit } from "@/types/database";

export function UnitBlock({ unit, forceOpen }: { unit: SyllabusUnit; forceOpen?: boolean }) {
  const [open, setOpen] = useState(false);
  const chapters = useSyllabusStore((s) => s.chaptersForUnit(unit.id));
  const isChapterComplete = useSyllabusStore((s) => s.isChapterComplete);
  const done = chapters.filter((c) => isChapterComplete(c.id)).length;
  const isOpen = forceOpen ?? open;

  return (
    <div className="editorial-rule border-b py-4">
      <button
        onClick={() => setOpen((o) => !o)}
        className="w-full flex items-center justify-between text-left gap-4"
      >
        <span className="text-base font-bold">{unit.name}</span>
        <span className="flex items-center gap-3 shrink-0">
          <span className="text-label-caps uppercase text-ink-muted">
            {done}/{chapters.length}
          </span>
          <span className="text-label-caps uppercase text-accent">{isOpen ? "Collapse" : "Expand"}</span>
        </span>
      </button>
      {isOpen && (
        <div className="mt-3 pl-1">
          {chapters.map((c) => (
            <ChapterRow key={c.id} chapter={c} />
          ))}
        </div>
      )}
    </div>
  );
}
