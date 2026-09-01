import type { Config } from "tailwindcss";

// Design tokens lifted from the "Kinetic Ledger" editorial system
// used across the Exam Quest reference screens — kept identical here.
const config: Config = {
  darkMode: "class",
  content: ["./src/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        surface: "rgb(var(--surface) / <alpha-value>)",
        "surface-container": "rgb(var(--surface-container) / <alpha-value>)",
        "surface-container-high": "rgb(var(--surface-container-high) / <alpha-value>)",
        ink: "rgb(var(--ink) / <alpha-value>)",
        "ink-muted": "rgb(var(--ink-muted) / <alpha-value>)",
        outline: "rgb(var(--outline) / <alpha-value>)",
        accent: "rgb(var(--accent) / <alpha-value>)",
        "on-accent": "rgb(var(--on-accent) / <alpha-value>)",
        error: "#ba1a1a",
      },
      fontFamily: {
        sans: ["var(--font-hanken)", "Hanken Grotesk", "Arial", "sans-serif"],
      },
      fontSize: {
        "display-xl": ["clamp(3.5rem, 10vw, 7.5rem)", { lineHeight: "0.86", letterSpacing: "-0.05em", fontWeight: "900" }],
        "headline-lg": ["clamp(2.4rem, 6vw, 4rem)", { lineHeight: "0.92", letterSpacing: "-0.03em", fontWeight: "900" }],
        "headline-md": ["2rem", { lineHeight: "1.1", letterSpacing: "-0.02em", fontWeight: "800" }],
        "label-caps": ["0.6875rem", { lineHeight: "1rem", letterSpacing: "0.15em", fontWeight: "700" }],
        "numeric-display": ["1.5rem", { lineHeight: "1", letterSpacing: "-0.02em", fontWeight: "900" }],
      },
      letterSpacing: {
        tightest: "-0.05em",
      },
      spacing: {
        edge: "40px",
        section: "80px",
      },
    },
  },
  plugins: [],
};

export default config;
