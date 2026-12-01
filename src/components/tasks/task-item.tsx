"use client";

import { useMemo, useState } from "react";
import { Checkbox } from "@/components/ui/checkbox";
import { useStudyStore } from "@/store/study-store";
import type { Task } from "@/types/database";

export function TaskItem({ task }: { task: Task }) {
  const [open, setOpen] = useState(false);
  const [newSubtask, setNewSubtask] = useState("");
  const toggleTask = useStudyStore((s) => s.toggleTask);
  const toggleSubtask = useStudyStore((s) => s.toggleSubtask);
  const addSubtask = useStudyStore((s) => s.addSubtask);
  const deleteTask = useStudyStore((s) => s.deleteTask);
  // Select the raw array and derive below — a selector that returns a fresh
  // array each call never settles and re-renders in a loop on zustand v5.
  const allSubtasks = useStudyStore((s) => s.subtasks);
  const subtasks = useMemo(
    () => allSubtasks.filter((st) => st.task_id === task.id),
    [allSubtasks, task.id]
  );

  const submitSubtask = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newSubtask.trim()) return;
    addSubtask(task.id, newSubtask.trim());
    setNewSubtask("");
  };

  return (
    <div className="editorial-rule border-b py-4">
      <div className="flex items-start gap-4 group">
        <div className="pt-1">
          <Checkbox checked={task.is_completed} onChange={() => toggleTask(task.id)} label={task.title} />
        </div>
        <div className="flex-1 min-w-0">
          <button
            onClick={() => setOpen((o) => !o)}
            aria-expanded={open}
            className={`text-left w-full text-lg font-medium ${
              task.is_completed ? "line-through text-ink-muted" : "text-ink"
            }`}
          >
            {task.title}
          </button>
          <div className="flex flex-wrap gap-2 mt-1.5 text-[10px] uppercase tracking-wide text-ink-muted">
            <span className="border border-outline px-2 py-0.5">{task.subject}</span>
            <span className="border border-outline px-2 py-0.5">{task.priority}</span>
            <span className="border border-outline px-2 py-0.5">{task.task_type}</span>
            {subtasks.length > 0 && (
              <span className="border border-outline px-2 py-0.5">
                {subtasks.filter((s) => s.is_completed).length}/{subtasks.length} subtasks
              </span>
            )}
          </div>
        </div>
        <button
          onClick={() => deleteTask(task.id)}
          className="opacity-0 group-hover:opacity-100 text-ink-muted hover:text-error text-xs uppercase transition-opacity"
        >
          Delete
        </button>
      </div>

      {open && (
        <div className="mt-4 ml-9 space-y-2">
          {subtasks.map((st) => (
            <div key={st.id} className="flex items-center gap-3">
              <Checkbox size="sm" checked={st.is_completed} onChange={() => toggleSubtask(st.id)} label={st.title} />
              <span className={`text-sm ${st.is_completed ? "line-through text-ink-muted" : ""}`}>
                {st.title}
              </span>
            </div>
          ))}
          <form onSubmit={submitSubtask} className="flex items-center gap-3 pt-1">
            <span className="w-4 h-4 border-2 border-dashed border-outline shrink-0" />
            <input
              value={newSubtask}
              onChange={(e) => setNewSubtask(e.target.value)}
              placeholder="+ Add subtask"
              className="text-sm bg-transparent outline-none placeholder:text-ink-muted flex-1"
            />
          </form>
        </div>
      )}
    </div>
  );
}
