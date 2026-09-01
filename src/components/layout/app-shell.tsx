"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useThemeStore } from "@/store/theme-store";
import { createClient } from "@/lib/supabase/client";

const NAV = [
  { href: "/dashboard", label: "Home", mobile: "Home" },
  { href: "/today", label: "Today", mobile: "Today" },
  { href: "/days", label: "Study Days", mobile: "Days" },
  { href: "/syllabus", label: "Full Syllabus", mobile: "Syllabus" },
  { href: "/progress", label: "Progress", mobile: null },
  { href: "/profile", label: "Profile", mobile: "Profile" },
];

export function AppShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const theme = useThemeStore((s) => s.theme);
  const toggle = useThemeStore((s) => s.toggle);

  const signOut = async () => {
    const supabase = createClient();
    await supabase.auth.signOut();
    router.push("/login");
  };

  return (
    <div className="min-h-screen flex flex-col">
      {/* Desktop header */}
      <header className="hidden md:flex items-center justify-between px-edge py-6 editorial-rule border-b">
        <Link href="/dashboard" className="text-headline-md leading-none tracking-tightest">
          DAILY<span className="text-accent">.</span>QUEST
        </Link>
        <nav className="flex items-center gap-8">
          {NAV.map((item) => (
            <Link
              key={item.href}
              href={item.href}
              className={`text-label-caps uppercase transition-opacity ${
                pathname?.startsWith(item.href)
                  ? "text-accent opacity-100"
                  : "text-ink-muted hover:opacity-100 opacity-70"
              }`}
            >
              {item.label}
            </Link>
          ))}
        </nav>
        <div className="flex items-center gap-4">
          <button
            onClick={toggle}
            className="text-label-caps uppercase border border-outline px-3 py-2 hover:bg-surface-container transition-colors"
          >
            {theme === "light" ? "Dark" : "Light"}
          </button>
          <button
            onClick={signOut}
            className="text-label-caps uppercase text-ink-muted hover:text-ink"
          >
            Log Out
          </button>
        </div>
      </header>

      {/* Mobile header */}
      <header className="md:hidden flex items-center justify-between px-6 py-5 editorial-rule border-b">
        <Link href="/dashboard" className="text-2xl font-black tracking-tightest">
          DAILY<span className="text-accent">.</span>QUEST
        </Link>
        <button
          onClick={toggle}
          className="text-label-caps uppercase border border-outline px-3 py-1.5"
        >
          {theme === "light" ? "Dark" : "Light"}
        </button>
      </header>

      <main className="flex-1 pb-24 md:pb-0">{children}</main>

      {/* Mobile bottom nav */}
      <nav className="md:hidden fixed bottom-0 inset-x-0 bg-surface editorial-rule border-t flex justify-around py-3 z-40">
        {NAV.filter((n) => n.mobile).map((item) => (
          <Link
            key={item.href}
            href={item.href}
            className={`text-[10px] uppercase tracking-wide font-bold ${
              pathname?.startsWith(item.href) ? "text-accent" : "text-ink-muted"
            }`}
          >
            {item.mobile}
          </Link>
        ))}
      </nav>
    </div>
  );
}
