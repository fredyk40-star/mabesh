import Link from "next/link";

import { Logo } from "@/components/Logo";

const portals = [
  {
    href: "/register",
    title: "Member Registration",
    text: "Join the welfare scheme. Takes about a minute on your phone.",
  },
  {
    href: "/volunteer",
    title: "Volunteer Desk",
    text: "Staff sign-in for registering members on a keypad phone.",
  },
  {
    href: "/oversight",
    title: "Oversight Dashboard",
    text: "Read-only welfare summary, audit trail and exports.",
  },
];

export default function Home() {
  return (
    <main className="mx-auto w-full max-w-4xl flex-1 px-5 py-10">
      <div className="flex flex-col items-center text-center">
        <Logo height={110} />
        <h1 className="mt-6 text-3xl font-bold">
          Gentil Ministry &amp; Prayer Camp
        </h1>
        <p className="gmpc-muted mt-2 text-xl">Welfare Management System</p>
      </div>

      <div className="mt-10 grid gap-5 sm:grid-cols-3">
        {portals.map((portal) => (
          <Link
            key={portal.href}
            href={portal.href}
            className="gmpc-card block no-underline transition hover:border-gmpc-accent"
          >
            <h2 className="text-xl font-semibold text-gmpc-primary">
              {portal.title}
            </h2>
            <p className="gmpc-muted mt-3 text-base">{portal.text}</p>
          </Link>
        ))}
      </div>
    </main>
  );
}
