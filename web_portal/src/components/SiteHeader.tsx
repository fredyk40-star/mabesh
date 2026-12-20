import Link from "next/link";
import type { ReactNode } from "react";

import { Logo } from "@/components/Logo";

/// One header for every screen. `width` is a full Tailwind max-width class so
/// the header lines up with the page content below it.
export function SiteHeader({
  children,
  width = "max-w-4xl",
}: {
  children?: ReactNode;
  width?: string;
}) {
  return (
    <header className="no-print border-b border-gmpc-border bg-white">
      <div
        className={`mx-auto flex w-full ${width} items-center justify-between gap-4 px-5 py-3`}
      >
        <Link
          href="/"
          className="flex min-w-0 items-center gap-3 text-gmpc-ink no-underline"
        >
          <Logo height={48} />
          <span className="min-w-0 leading-tight">
            <span className="block text-sm font-bold sm:text-base">
              Gentil Ministry &amp; Prayer Camp
            </span>
            <span className="gmpc-muted hidden text-sm sm:block">
              Welfare Management System
            </span>
          </span>
        </Link>
        {children ? <div className="shrink-0">{children}</div> : null}
      </div>
    </header>
  );
}
