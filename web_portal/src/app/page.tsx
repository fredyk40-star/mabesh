import Link from "next/link";

import {
  ChartIcon,
  ChevronRightIcon,
  KeypadIcon,
} from "@/components/Icons";
import { Logo } from "@/components/Logo";
import { SiteFooter } from "@/components/SiteFooter";
import { SiteHeader } from "@/components/SiteHeader";

const staffPortals = [
  {
    href: "/volunteer",
    title: "Volunteer Desk",
    text: "Staff sign-in for registering members on a keypad phone.",
    Icon: KeypadIcon,
  },
  {
    href: "/oversight",
    title: "Oversight Dashboard",
    text: "Read-only welfare summary, audit trail and exports.",
    Icon: ChartIcon,
  },
];

export default function Home() {
  return (
    <>
      <SiteHeader>
        <Link
          href="/login"
          className="gmpc-button gmpc-button-outline gmpc-button-sm"
        >
          Staff sign in
        </Link>
      </SiteHeader>

      <main className="mx-auto w-full max-w-4xl flex-1 px-5 py-8 sm:py-12">
        <section className="gmpc-hero">
          {/* A dotted arc along the bottom edge echoes the dashed lines in the logo. */}
          <svg
            aria-hidden="true"
            className="pointer-events-none absolute inset-x-0 bottom-0 h-16 w-full opacity-30"
            viewBox="0 0 944 64"
            preserveAspectRatio="none"
            fill="none"
            stroke="#ffffff"
            strokeWidth="3"
            strokeLinecap="round"
            strokeDasharray="2 12"
          >
            <path d="M0 58C260 4 620 4 944 50" />
          </svg>

          <div className="relative max-w-xl">
            <h1 className="text-4xl sm:text-5xl">
              Join the GMPC welfare scheme
            </h1>
            <p className="mt-4 text-lg text-white/90">
              Register once and get your member code. The treasurer reviews
              it, then records your payments against it. Takes about a minute
              on your phone.
            </p>
            <Link
              href="/register"
              className="gmpc-button gmpc-button-gold mt-7 w-full sm:w-auto"
            >
              Register as a member
            </Link>
          </div>

          <div className="gmpc-hero-logo relative">
            <Logo height={170} />
          </div>
        </section>

        <section className="mt-10" aria-labelledby="staff-heading">
          <h2 id="staff-heading" className="text-lg font-bold">
            For staff
          </h2>
          <div className="mt-3 grid gap-3 sm:grid-cols-2">
            {staffPortals.map(({ href, title, text, Icon }) => (
              <Link key={href} href={href} className="gmpc-link-row">
                <span className="gmpc-icon-tile">
                  <Icon />
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block text-lg font-semibold">{title}</span>
                  <span className="gmpc-muted mt-0.5 block text-base">
                    {text}
                  </span>
                </span>
                <ChevronRightIcon className="gmpc-muted shrink-0" />
              </Link>
            ))}
          </div>
        </section>
      </main>

      <SiteFooter />
    </>
  );
}
