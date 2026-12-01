"use client";

import { memo } from "react";
import { Checkbox } from "@/components/ui/checkbox";
import { useSyllabusStore } from "@/store/syllabus-store";
import type { SyllabusChapter } from "@/types/database";

// Memoised + subscribed to a single boolean, so ticking one topic re-renders
// one row instead of every open row in the syllabus.
export const ChapterRow = memo(function ChapterRow({ chapter }: { chapter: SyllabusChapter }) {
  const isComplete = useSyllabusStore((s) => s.completedIds.has(chapter.id));
  const toggleChapter = useSyllabusStore((s) => s.toggleChapter);

  return (
    <div className="flex items-start gap-3 py-3 editorial-rule border-b last:border-b-0">
      <div className="pt-0.5">
        <Checkbox
          size="sm"
          checked={isComplete}
          onChange={() => toggleChapter(chapter.id)}
          label={chapter.name}
        />
      </div>
      <p className={`text-sm leading-relaxed ${isComplete ? "line-through text-ink-muted" : ""}`}>
        {chapter.name}
      </p>
    </div>
  );
});
