/**
 * Placeholder block shown while data loads. Square-cornered and tinted with the
 * existing surface token so it sits inside the editorial layout without
 * introducing a new visual element.
 */
export function Skeleton({
  className = "",
  inline = false,
}: {
  className?: string;
  /** Render inline (e.g. for a number inside a heading) instead of as a block. */
  inline?: boolean;
}) {
  return (
    <span
      aria-hidden="true"
      className={`${inline ? "inline-block" : "block"} bg-surface-container-high motion-safe:animate-pulse ${className}`}
    />
  );
}

/** One line of small-caps label text (11px text on a 16px line). */
export function SkeletonLabel({ className = "w-24" }: { className?: string }) {
  return (
    <span aria-hidden="true" className="flex h-4 items-center">
      <Skeleton className={`h-2.5 ${className}`} />
    </span>
  );
}

/** Wraps a skeleton layout so assistive tech announces one "loading" state, not a pile of blocks. */
export function SkeletonRegion({
  label = "Loading",
  className = "",
  children,
}: {
  label?: string;
  className?: string;
  children: React.ReactNode;
}) {
  return (
    <div role="status" aria-busy="true" className={className}>
      <span className="sr-only">{label}…</span>
      {children}
    </div>
  );
}
