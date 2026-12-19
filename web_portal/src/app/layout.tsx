import type { Metadata } from "next";

import { AuthHashHandler } from "@/components/AuthHashHandler";

import "./globals.css";

export const metadata: Metadata = {
  title: "GMPC Welfare Portal",
  description: "Gentil Ministry & Prayer Camp Welfare Management System",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en" className="h-full antialiased">
      <body className="min-h-full flex flex-col">
        <AuthHashHandler />
        {children}
      </body>
    </html>
  );
}
