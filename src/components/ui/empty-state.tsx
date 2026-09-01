export function EmptyState({
  title,
  subtitle,
  actionLabel,
  onAction,
}: {
  title: string;
  subtitle: string;
  actionLabel: string;
  onAction: () => void;
}) {
  return (
    <div className="flex flex-col items-center justify-center text-center py-24 px-8">
      <h3 className="text-headline-md leading-none mb-4 whitespace-pre-line">{title}</h3>
      <p className="text-ink-muted text-label-caps uppercase mb-8 whitespace-pre-line">{subtitle}</p>
      <button
        onClick={onAction}
        className="bg-accent text-on-accent px-8 py-4 text-label-caps uppercase tracking-widest hover:opacity-90 transition-opacity"
      >
        {actionLabel}
      </button>
    </div>
  );
}
