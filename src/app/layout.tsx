import type { Metadata } from "next";
import "./globals.css";
import { ThemeInit } from "@/components/layout/theme-init";

export const metadata: Metadata = {
  title: "DAILY QUEST",
  description: "Your preparation. Your system. Your progress.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link
          href="https://fonts.googleapis.com/css2?family=Hanken+Grotesk:wght@400;500;700;800;900&display=swap"
          rel="stylesheet"
        />
      </head>
      <body className="font-sans antialiased min-h-screen">
        <ThemeInit />
        {children}
      </body>
    </html>
  );
}
