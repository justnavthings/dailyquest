"use client";

import { memo, useId, useMemo, useState } from "react";
import { UnitBlock, chapterMatches } from "@/components/syllabus/unit-block";
import { useSyllabusStore } from "@/store/syllabus-store";
import type { SubjectRow, SyllabusChapter } from "@/types/database";

const NO_CHAPTERS: SyllabusChapter[] = [];

export const SubjectSection = memo(function SubjectSection({
  subject,
  index,
  searchTerm,
}: {
  subject: SubjectRow;
  index: number;
  searchTerm: string;
}) {
  const [open, setOpen] = useState(true);
  const listId = useId();

  // Select raw store values only; derive below
  const allUnits = useSyllabusStore((s) => s.units);
  const chaptersByUnit = useSyllabusStore((s) => s.chaptersByUnit);
  const percent = useSyllabusStore((s) => s.subjectPercent(subject.id));

  const units = useMemo(
    () => allUnits.filter((u) => u.subject_id === subject.id),
    [allUnits, subject.id]
  );

  const term = searchTerm.trim().toLowerCase();

  const visibleUnits = useMemo(() => {
    if (!term) return units;
    return units.filter(
      (u) =>
        u.name.toLowerCase().includes(term) ||
        (chaptersByUnit[u.id] ?? NO_CHAPTERS).some((c) => chapterMatches(c, term))
    );
  }, [units, chaptersByUnit, term]);

  if (term && visibleUnits.length === 0) return null;

  return (
    <section className="mb-16">
      <div className="flex items-end justify-between mb-6">
        <div>
          <p className="text-label-caps uppercase text-ink-muted mb-1">
            {String(index).padStart(2, "0")}
          </p>

          <h2 className="text-headline-lg leading-none">
            {subject.name.toUpperCase()}
          </h2>
        </div>

        <div className="text-right">
          <p className="text-numeric-display text-4xl">
            {percent}%
          </p>

          <p className="text-label-caps uppercase text-ink-muted">
            Complete
          </p>
        </div>
      </div>

      <button
        onClick={() => setOpen((o) => !o)}
        aria-expanded={open}
        aria-controls={listId}
        className="text-label-caps uppercase text-accent mb-4"
      >
        {open ? "Collapse Subject" : "Expand Subject"}
      </button>

      {open && (
        <div id={listId} className="editorial-rule border-t">
          {visibleUnits.map((u) => (
            <UnitBlock
              key={u.id}
              unit={u}
              forceOpen={term ? true : undefined}
              filterTerm={term || undefined}
            />
          ))}
        </div>
      )}
    </section>
  );
});
