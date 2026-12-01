"use client";

export function Checkbox({
  checked,
  onChange,
  size = "md",
  label,
}: {
  checked: boolean;
  onChange: () => void;
  size?: "sm" | "md";
  /** Accessible name for screen readers; not rendered visually. */
  label?: string;
}) {
  const dims = size === "sm" ? "w-4 h-4" : "w-5 h-5";
  return (
    <button
      type="button"
      onClick={onChange}
      aria-pressed={checked}
      aria-label={label}
      className={`${dims} shrink-0 border-2 flex items-center justify-center transition-colors ${
        checked ? "bg-accent border-accent" : "border-outline hover:border-ink"
      }`}
    >
      {checked && (
        <svg viewBox="0 0 12 10" className="w-2.5 h-2.5" fill="none" aria-hidden="true">
          <path d="M1 5L4.5 8.5L11 1" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
      )}
    </button>
  );
}
