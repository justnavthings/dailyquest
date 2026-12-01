import { AppShell } from "@/components/layout/app-shell";
import { DaysSkeleton } from "@/components/skeletons/page-skeletons";

// Shown instantly on navigation while the route's code is fetched.
export default function Loading() {
  return (
    <AppShell>
      <DaysSkeleton />
    </AppShell>
  );
}
