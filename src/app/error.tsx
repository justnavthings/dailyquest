"use client";

import { useEffect } from "react";
import { EmptyState } from "@/components/ui/empty-state";

// Catches render errors in any route so a crash shows a retry instead of a blank page.
export default function RouteError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  useEffect(() => {
    console.error(error);
  }, [error]);

  return (
    <div className="min-h-screen flex items-center justify-center">
      <EmptyState
        title={"SOMETHING\nBROKE."}
        subtitle={"Your data is safe.\nTry that again."}
        actionLabel="Try Again"
        onAction={reset}
      />
    </div>
  );
}
