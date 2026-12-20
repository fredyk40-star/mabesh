import type { Metadata, Viewport } from "next";
import { Fraunces, Public_Sans } from "next/font/google";

import { AuthHashHandler } from "@/components/AuthHashHandler";

import "./globals.css";

// Warm serif for headings, very legible sans for forms and tables.
const display = Fraunces({
  subsets: ["latin"],
  variable: "--font-display",
  display: "swap",
});

const body = Public_Sans({
  subsets: ["latin"],
  variable: "--font-body",
  display: "swap",
});

export const metadata: Metadata = {
  title: "GMPC Welfare Portal",
  description: "Gentil Ministry & Prayer Camp Welfare Management System",
};

export const viewport: Viewport = {
  themeColor: "#0b4dbb",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html
      lang="en"
      className={`h-full antialiased ${display.variable} ${body.variable}`}
    >
      <body className="min-h-full flex flex-col">
        <AuthHashHandler />
        {children}
      </body>
    </html>
  );
}
