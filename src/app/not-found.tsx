import Link from "next/link";

export default function NotFound() {
  return (
    <div className="min-h-screen flex flex-col items-center justify-center text-center py-24 px-8">
      <h1 className="text-headline-md leading-none mb-4">
        PAGE
        <br />
        NOT FOUND.
      </h1>
      <p className="text-ink-muted text-label-caps uppercase mb-8">Nothing lives at this address.</p>
      <Link
        href="/dashboard"
        className="bg-accent text-on-accent px-8 py-4 text-label-caps uppercase tracking-widest hover:opacity-90 transition-opacity"
      >
        Back To Dashboard
      </Link>
    </div>
  );
}
