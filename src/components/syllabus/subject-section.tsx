"use client";

import { useState } from "react";
import { UnitBlock } from "@/components/syllabus/unit-block";
import { useSyllabusStore } from "@/store/syllabus-store";
import type { SubjectRow } from "@/types/database";

export function SubjectSection({
  subject,
  index,
  searchTerm,
}: {
  subject: SubjectRow;
  index: number;
  searchTerm: string;
}) {
  const [open, setOpen] = useState(true);
  const units = useSyllabusStore((s) => s.unitsForSubject(subject.id));
  const chapters = useSyllabusStore((s) => s.chapters);
  const percent = useSyllabusStore((s) => s.subjectPercent(subject.id));

  const term = searchTerm.trim().toLowerCase();
  const matchingUnitIds = term
    ? new Set(
        units
          .filter((u) => {
            const unitMatches = u.name.toLowerCase().includes(term);
            const chapterMatches = chapters.some(
              (c) => c.unit_id === u.id && c.name.toLowerCase().includes(term)
            );
            return unitMatches || chapterMatches;
          })
          .map((u) => u.id)
      )
    : null;

  const visibleUnits = matchingUnitIds ? units.filter((u) => matchingUnitIds.has(u.id)) : units;

  if (term && visibleUnits.length === 0) return null;

  return (
    <section className="mb-16">
      <div className="flex items-end justify-between mb-6">
        <div>
          <p className="text-label-caps uppercase text-ink-muted mb-1">{String(index).padStart(2, "0")}</p>
          <h2 className="text-headline-lg leading-none">{subject.name.toUpperCase()}</h2>
        </div>
        <div className="text-right">
          <p className="text-numeric-display text-4xl">{percent}%</p>
          <p className="text-label-caps uppercase text-ink-muted">Complete</p>
        </div>
      </div>
      <button
        onClick={() => setOpen((o) => !o)}
        className="text-label-caps uppercase text-accent mb-4"
      >
        {open ? "Collapse Subject" : "Expand Subject"}
      </button>
      {open && (
        <div className="editorial-rule border-t">
          {visibleUnits.map((u) => (
            <UnitBlock key={u.id} unit={u} forceOpen={term ? true : undefined} />
          ))}
        </div>
      )}
    </section>
  );
}
