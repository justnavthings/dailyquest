import type { Metadata, Viewport } from "next";
import { Hanken_Grotesk } from "next/font/google";
import "./globals.css";
import { AuthListener } from "@/components/layout/auth-listener";
import { ThemeInit } from "@/components/layout/theme-init";

// Self-hosted at build time: no render-blocking request to Google Fonts and no
// layout shift while the font loads. Same family and weights as before.
const hanken = Hanken_Grotesk({
  subsets: ["latin"],
  weight: ["400", "500", "700", "800", "900"],
  display: "swap",
  variable: "--font-hanken",
});

export const metadata: Metadata = {
  title: {
    default: "DAILY QUEST",
    template: "%s · DAILY QUEST",
  },
  description: "Your preparation. Your system. Your progress.",
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#fcf9f1" },
    { media: "(prefers-color-scheme: dark)", color: "#0f0f0d" },
  ],
};

// Runs before first paint so a saved dark theme never flashes light on load.
const themeScript = `try{if(localStorage.getItem("nq-theme")==="dark")document.documentElement.classList.add("dark")}catch(e){}`;

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={hanken.variable} suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{ __html: themeScript }} />
      </head>
      <body className="font-sans antialiased min-h-screen">
        <ThemeInit />
        <AuthListener />
        {children}
      </body>
    </html>
  );
}
