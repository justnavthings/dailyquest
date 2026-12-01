"use client";

import { memo, useId, useMemo, useState } from "react";
import { ChapterRow } from "@/components/syllabus/chapter-row";
import { useSyllabusStore } from "@/store/syllabus-store";
import type { SyllabusChapter, SyllabusUnit } from "@/types/database";

const NO_CHAPTERS: SyllabusChapter[] = [];

export function chapterMatches(chapter: SyllabusChapter, term: string) {
  return (
    chapter.name.toLowerCase().includes(term) ||
    (chapter.detail?.toLowerCase().includes(term) ?? false)
  );
}

export const UnitBlock = memo(function UnitBlock({
  unit,
  forceOpen,
  filterTerm,
}: {
  unit: SyllabusUnit;
  forceOpen?: boolean;
  /** Lower-cased search term. When set, only matching topics are listed. */
  filterTerm?: string;
}) {
  const [open, setOpen] = useState(false);
  const listId = useId();

  // Stable array reference from the store index — no per-render filtering of the whole syllabus.
  const chapters = useSyllabusStore((s) => s.chaptersByUnit[unit.id]) ?? NO_CHAPTERS;
  // A number, so this block only re-renders when its own count changes.
  const done = useSyllabusStore((s) => {
    let count = 0;
    for (const chapter of s.chaptersByUnit[unit.id] ?? NO_CHAPTERS) {
      if (s.completedIds.has(chapter.id)) count += 1;
    }
    return count;
  });

  const isOpen = forceOpen ?? open;

  // Topics are only rendered while the unit is open (lazy), and narrowed to the search hits.
  const visibleChapters = useMemo(() => {
    if (!isOpen) return NO_CHAPTERS;
    if (!filterTerm) return chapters;
    const hits = chapters.filter((chapter) => chapterMatches(chapter, filterTerm));
    // The unit itself matched (not a topic inside it) — show everything.
    return hits.length ? hits : chapters;
  }, [isOpen, filterTerm, chapters]);

  return (
    <div className="editorial-rule border-b py-4">
      <button
        onClick={() => setOpen((o) => !o)}
        aria-expanded={isOpen}
        aria-controls={listId}
        className="w-full flex items-center justify-between text-left gap-4"
      >
        <span className="text-base font-bold">
          {unit.name}
        </span>

        <span className="flex items-center gap-3 shrink-0">
          <span className="text-label-caps uppercase text-ink-muted">
            {done}/{chapters.length}
          </span>

          <span className="text-label-caps uppercase text-accent">
            {isOpen ? "Collapse" : "Expand"}
          </span>
        </span>
      </button>

      {isOpen && (
        <div id={listId} className="mt-3 pl-1">
          {visibleChapters.map((chapter) => (
            <ChapterRow
              key={chapter.id}
              chapter={chapter}
            />
          ))}
        </div>
      )}
    </div>
  );
});
