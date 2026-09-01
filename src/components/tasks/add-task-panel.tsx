"use client";

import { useState } from "react";
import { useStudyStore } from "@/store/study-store";
import type { Priority, Subject, TaskType } from "@/types/database";

const SUBJECTS: Subject[] = ["Physics", "Chemistry", "Biology", "Other"];
const PRIORITIES: Priority[] = ["Low", "Medium", "High"];
const TYPES: TaskType[] = ["Study", "Revision", "Practice Questions", "Mock Test", "Other"];

export function AddTaskPanel({ dayId, onDone }: { dayId: string; onDone?: () => void }) {
  const addTask = useStudyStore((s) => s.addTask);
  const [title, setTitle] = useState("");
  const [subject, setSubject] = useState<Subject>("Physics");
  const [priority, setPriority] = useState<Priority>("Medium");
  const [taskType, setTaskType] = useState<TaskType>("Study");
  const [submitting, setSubmitting] = useState(false);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!title.trim()) return;
    setSubmitting(true);
    await addTask({ study_day_id: dayId, title: title.trim(), subject, priority, task_type: taskType });
    setSubmitting(false);
    setTitle("");
    onDone?.();
  };

  return (
    <form onSubmit={submit} className="border border-outline p-6 space-y-5">
      <div>
        <label className="text-label-caps uppercase text-ink-muted block mb-2">Task Name</label>
        <input
          autoFocus
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="e.g. Complete Kinematics"
          className="w-full bg-transparent border-b border-outline pb-2 text-lg outline-none focus:border-accent"
        />
      </div>

      <div className="grid grid-cols-3 gap-4">
        <div>
          <label className="text-label-caps uppercase text-ink-muted block mb-2">Subject</label>
          <select
            value={subject}
            onChange={(e) => setSubject(e.target.value as Subject)}
            className="w-full bg-transparent border-b border-outline pb-2 outline-none"
          >
            {SUBJECTS.map((s) => (
              <option key={s} value={s}>{s}</option>
            ))}
          </select>
        </div>
        <div>
          <label className="text-label-caps uppercase text-ink-muted block mb-2">Priority</label>
          <select
            value={priority}
            onChange={(e) => setPriority(e.target.value as Priority)}
            className="w-full bg-transparent border-b border-outline pb-2 outline-none"
          >
            {PRIORITIES.map((p) => (
              <option key={p} value={p}>{p}</option>
            ))}
          </select>
        </div>
        <div>
          <label className="text-label-caps uppercase text-ink-muted block mb-2">Type</label>
          <select
            value={taskType}
            onChange={(e) => setTaskType(e.target.value as TaskType)}
            className="w-full bg-transparent border-b border-outline pb-2 outline-none"
          >
            {TYPES.map((t) => (
              <option key={t} value={t}>{t}</option>
            ))}
          </select>
        </div>
      </div>

      <button
        type="submit"
        disabled={submitting}
        className="bg-accent text-on-accent px-6 py-3 text-label-caps uppercase tracking-widest hover:opacity-90 disabled:opacity-50"
      >
        {submitting ? "Adding…" : "Add Task"}
      </button>
    </form>
  );
}
