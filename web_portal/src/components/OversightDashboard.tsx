"use client";

import { useEffect, useState } from "react";
import Link from "next/link";

export type MemberRow = {
  id: string;
  member_code: string | null;
  full_name: string;
  phone: string | null;
  group_name: string | null;
  status: string;
};

export type PaymentRow = {
  id: string;
  member_id: string;
  year: number;
  month: number;
  amount: number;
  status: string;
  void_reason: string | null;
  recorded_by: string | null;
  created_at: string;
  updated_at: string;
};

export type SettingRow = {
  year: number;
  monthly_amount: number;
  annual_target: number;
  carry_over_arrears: boolean;
};

export type StaffRow = { id: string; email: string; role: string };

const months = [
  "Jan", "Feb", "Mar", "Apr", "May", "Jun",
  "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
];

type Tab = "overview" | "members" | "audit";

type Props = {
  year: number;
  years: number[];
  settings: SettingRow[];
  members: MemberRow[];
  payments: PaymentRow[];
  staff: StaffRow[];
  role: string;
};

export function OversightDashboard({
  year,
  years,
  settings,
  members,
  payments,
  staff,
  role,
}: Props) {
  const [notice, setNotice] = useState("");
  const [query, setQuery] = useState("");
  const [tab, setTab] = useState<Tab>("overview");
  const [slide, setSlide] = useState(0);
  const [paused, setPaused] = useState(false);

  const setting = settings.find((item) => item.year === year);
  const priorSetting = settings.find((item) => item.year === year - 1);
  const currentPayments = payments.filter((item) => item.year === year);
  const priorPayments = payments.filter((item) => item.year === year - 1);

  const paid = currentPayments.filter((item) => item.status === "paid");
  const collected = paid.reduce((sum, item) => sum + Number(item.amount), 0);
  const activeMembers = members.filter((item) => item.status === "active");
  const target =
    Number(setting?.annual_target ?? 0) * activeMembers.length;
  const monthly = Number(setting?.monthly_amount ?? 20);

  const priorPaid = priorPayments.filter((item) => item.status === "paid");
  const priorCollected = priorPaid.reduce(
    (sum, item) => sum + Number(item.amount), 0,
  );
  const priorExpected = Number(priorSetting?.monthly_amount ?? monthly) * 12;
  const arrears = Math.max(0, priorExpected - priorCollected);

  const emailFor = (id: string | null) =>
    (id && staff.find((item) => item.id === id)?.email) || "—";
  const nameFor = (id: string) =>
    members.find((item) => item.id === id)?.member_code ??
    members.find((item) => item.id === id)?.full_name ??
    "Pending ID";

  function exportCsv() {
    const rows: (string | number)[][] = [
      ["Year", "Member", "Month", "Amount (GH₵)", "Status", "Void Reason", "Recorded By"],
      ...payments.map((item) => [
        item.year,
        nameFor(item.member_id),
        months[item.month - 1] ?? item.month,
        Number(item.amount).toFixed(2),
        item.status,
        item.void_reason ?? "",
        emailFor(item.recorded_by),
      ]),
    ];
    const csv = rows
      .map((row) =>
        row
          .map((value) => `"${String(value).replaceAll('"', '""')}"`)
          .join(","),
      )
      .join("\r\n");
    const url = URL.createObjectURL(
      new Blob(["\uFEFF", csv], { type: "text/csv;charset=utf-8" }),
    );
    const link = document.createElement("a");
    link.href = url;
    link.download = `gmpc-welfare-${year}.csv`;
    link.click();
    URL.revokeObjectURL(url);
    setNotice("CSV downloaded.");
  }

  const audit = payments.filter(
    (item) => item.status === "voided" || item.void_reason,
  );

  const search = query.trim().toLowerCase();
  const shownMembers = search
    ? members.filter(
        (member) =>
          member.full_name.toLowerCase().includes(search) ||
          (member.member_code ?? "").toLowerCase().includes(search) ||
          (member.group_name ?? "").toLowerCase().includes(search),
      )
    : members;

  const paidCountFor = (memberId: string) =>
    currentPayments.filter(
      (item) => item.member_id === memberId && item.status === "paid",
    ).length;

  const monthPaidCount = (month: number) =>
    currentPayments.filter(
      (item) => item.month === month && item.status === "paid",
    ).length;

  const progress = target > 0 ? Math.min(100, (collected / target) * 100) : 0;

  const slides = [
    {
      label: "Collected",
      value: `GH₵ ${collected.toFixed(2)}`,
      sub: `of GH₵ ${target.toFixed(2)} group target`,
      tone: "text-gmpc-primary",
    },
    {
      label: "Monthly amount",
      value: `GH₵ ${monthly.toFixed(2)}`,
      sub: `${paid.length} paid entries in ${year}`,
      tone: "text-gmpc-accent",
    },
    {
      label: setting?.carry_over_arrears ? "Carry-over arrears" : "Fresh start",
      value: setting?.carry_over_arrears
        ? `GH₵ ${arrears.toFixed(2)}`
        : "None carried",
      sub: `${year - 1}: ${priorPaid.length} paid · GH₵ ${priorCollected.toFixed(2)}`,
      tone: "text-gmpc-ink",
    },
    {
      label: "Active members",
      value: `${activeMembers.length}`,
      sub: `of ${members.length} registered`,
      tone: "text-gmpc-primary",
    },
  ];

  useEffect(() => {
    if (paused) return;
    const id = setInterval(() => {
      setSlide((current) => (current + 1) % slides.length);
    }, 3600);
    return () => clearInterval(id);
  }, [paused, slides.length]);

  return (
    <div className="w-full">
      <div className="no-print flex flex-wrap items-center justify-between gap-4">
        <div className="animate-fade-in">
          <h1 className="text-2xl font-bold">Oversight Dashboard</h1>
          <p className="gmpc-muted mt-1 text-base">
            Read-only view · signed in as {role}
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          {years.map((item) => (
            <Link
              key={item}
              href={`/oversight?year=${item}`}
              className={`gmpc-button ${
                item === year ? "gmpc-button-primary" : "gmpc-button-outline"
              }`}
            >
              {item}
            </Link>
          ))}
          <button
            type="button"
            className="gmpc-button gmpc-button-accent"
            onClick={exportCsv}
          >
            Download CSV
          </button>
          <button
            type="button"
            className="gmpc-button gmpc-button-outline"
            onClick={() => window.print()}
          >
            Print / PDF
          </button>
        </div>
      </div>

      {notice && <p className="gmpc-muted no-print mt-3">{notice}</p>}

      {/* Slideshow carousel of key metrics */}
      <div
        className="no-print mt-6 overflow-hidden rounded-2xl border border-gmpc-border bg-gmpc-surface p-4 sm:p-6"
        onMouseEnter={() => setPaused(true)}
        onMouseLeave={() => setPaused(false)}
      >
        <div className="flex items-center justify-between gap-3">
          <p className="text-sm font-semibold uppercase tracking-wide text-gmpc-muted">
            Highlights
          </p>
          <div className="flex gap-2">
            {slides.map((_, index) => (
              <button
                key={index}
                type="button"
                aria-label={`Show slide ${index + 1}`}
                className={`gmpc-carousel-dot ${
                  index === slide ? "gmpc-carousel-dot-active" : ""
                }`}
                onClick={() => setSlide(index)}
              />
            ))}
          </div>
        </div>
        <div className="relative mt-3 min-h-[96px]">
          {slides.map((item, index) => (
            <div
              key={item.label}
              className={`absolute inset-0 flex flex-col justify-center transition-all duration-500 ${
                index === slide
                  ? "translate-x-0 opacity-100"
                  : index < slide
                    ? "-translate-x-6 opacity-0"
                    : "translate-x-6 opacity-0"
              }`}
              aria-hidden={index !== slide}
            >
              <p className="text-base font-semibold text-gmpc-muted">
                {item.label}
              </p>
              <p className={`mt-1 text-3xl font-bold ${item.tone}`}>
                {item.value}
              </p>
              <p className="gmpc-muted mt-1 text-sm">{item.sub}</p>
            </div>
          ))}
        </div>
      </div>

      {/* Progress */}
      <div className="no-print mt-5 gmpc-card gmpc-card-hover">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <p className="font-semibold">Collection progress</p>
          <p className="gmpc-muted text-sm">{progress.toFixed(0)}%</p>
        </div>
        <div className="gmpc-progress mt-3">
          <span style={{ width: `${progress}%` }} />
        </div>
        <div className="mt-3 grid grid-cols-2 gap-2 sm:grid-cols-3 md:grid-cols-4">
          {months.map((month, index) => (
            <div
              key={month}
              className="flex items-center justify-between rounded-lg border border-gmpc-border bg-white px-3 py-2 text-sm transition hover:border-gmpc-accent"
            >
              <span className="font-medium">{month}</span>
              <span className="gmpc-muted">{monthPaidCount(index + 1)} paid</span>
            </div>
          ))}
        </div>
      </div>

      {/* Tabs */}
      <div className="no-print mt-6 flex flex-wrap gap-2">
        {(
          [
            { id: "overview", label: "Overview" },
            { id: "members", label: "Members" },
            { id: "audit", label: "Audit log" },
          ] as { id: Tab; label: string }[]
        ).map((item) => (
          <button
            key={item.id}
            type="button"
            className={`gmpc-tab ${tab === item.id ? "gmpc-tab-active" : ""}`}
            onClick={() => setTab(item.id)}
          >
            {item.label}
          </button>
        ))}
      </div>

      <div className="mt-4">
        {tab === "overview" && (
          <div key="overview" className="animate-fade-in grid gap-4 md:grid-cols-2">
            <div className="gmpc-card gmpc-card-hover">
              <h2 className="text-lg font-semibold">Quick summary</h2>
              <ul className="mt-3 space-y-2 text-base">
                <li className="flex items-center justify-between">
                  <span className="gmpc-muted">Paid entries</span>
                  <span className="font-semibold">{paid.length}</span>
                </li>
                <li className="flex items-center justify-between">
                  <span className="gmpc-muted">Active members</span>
                  <span className="font-semibold">{activeMembers.length}</span>
                </li>
                <li className="flex items-center justify-between">
                  <span className="gmpc-muted">Collected</span>
                  <span className="font-semibold">GH₵ {collected.toFixed(2)}</span>
                </li>
                <li className="flex items-center justify-between">
                  <span className="gmpc-muted">Target</span>
                  <span className="font-semibold">GH₵ {target.toFixed(2)}</span>
                </li>
                <li className="flex items-center justify-between">
                  <span className="gmpc-muted">Monthly amount</span>
                  <span className="font-semibold">GH₵ {monthly.toFixed(2)}</span>
                </li>
                <li className="flex items-center justify-between">
                  <span className="gmpc-muted">Voided / audit entries</span>
                  <span className="font-semibold">{audit.length}</span>
                </li>
              </ul>
            </div>
            <div className="gmpc-card gmpc-card-hover">
              <h2 className="text-lg font-semibold">Top members by paid months</h2>
              <ul className="mt-3 space-y-2">
                {members
                  .map((member) => ({
                    member,
                    count: paidCountFor(member.id),
                  }))
                  .sort((a, b) => b.count - a.count)
                  .slice(0, 6)
                  .map(({ member, count }) => (
                    <li
                      key={member.id}
                      className="flex items-center justify-between rounded-lg border border-gmpc-border bg-white px-3 py-2 transition hover:border-gmpc-accent"
                    >
                      <span className="truncate font-medium">
                        {member.full_name}
                      </span>
                      <span
                        className={`ml-3 shrink-0 rounded-full px-2 py-0.5 text-sm font-semibold ${
                          count === 12
                            ? "bg-green-100 text-green-700"
                            : "bg-slate-100 text-slate-700"
                        }`}
                      >
                        {count}/12
                      </span>
                    </li>
                  ))}
                {members.length === 0 && (
                  <li className="gmpc-muted">No members registered yet.</li>
                )}
              </ul>
            </div>
          </div>
        )}

        {tab === "members" && (
          <div key="members" className="animate-fade-in">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <h2 className="text-xl font-semibold">
                Member payment status — {year}
              </h2>
              <input
                className="gmpc-input no-print max-w-xs"
                placeholder="Search name, code or group"
                aria-label="Search members"
                value={query}
                onChange={(event) => setQuery(event.target.value)}
              />
            </div>
            <div className="gmpc-card mt-3 hidden max-h-[60vh] overflow-auto sm:block">
              <table className="gmpc-table">
                <thead>
                  <tr>
                    <th className="sticky left-0 z-10 min-w-40 bg-gmpc-surface">
                      Member
                    </th>
                    <th>Code</th>
                    <th>Group</th>
                    <th>Paid</th>
                    {months.map((month) => (
                      <th key={month}>{month}</th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {shownMembers.map((member) => {
                    const memberPayments = currentPayments.filter(
                      (item) => item.member_id === member.id,
                    );
                    const paidMonths = paidCountFor(member.id);
                    return (
                      <tr
                        key={member.id}
                        className="transition hover:bg-white/60"
                      >
                        <td className="sticky left-0 z-10 bg-gmpc-surface font-semibold">
                          {member.full_name}
                        </td>
                        <td>{member.member_code ?? "Pending ID"}</td>
                        <td>{member.group_name ?? "—"}</td>
                        <td
                          className={
                            paidMonths === 12
                              ? "font-semibold text-green-700"
                              : "font-semibold"
                          }
                        >
                          {paidMonths}/12
                        </td>
                        {months.map((month, index) => {
                          const entry = memberPayments.find(
                            (item) => item.month === index + 1,
                          );
                          return (
                            <td key={month}>
                              {entry?.status === "paid"
                                ? "✓"
                                : entry?.status === "voided"
                                  ? "V"
                                  : "—"}
                            </td>
                          );
                        })}
                      </tr>
                    );
                  })}
                </tbody>
                <tfoot>
                  <tr className="font-semibold">
                    <td className="sticky left-0 z-10 bg-gmpc-surface">
                      Paid this month
                    </td>
                    <td colSpan={3} />
                    {months.map((month, index) => (
                      <td key={month}>{monthPaidCount(index + 1)}</td>
                    ))}
                  </tr>
                </tfoot>
              </table>
              {members.length === 0 && (
                <p className="gmpc-muted mt-3">No members registered yet.</p>
              )}
                            {members.length > 0 && shownMembers.length === 0 && (
            <p className="gmpc-muted mt-3">No member matches that search.</p>
          )}
            </div>
            <div className="mt-3 grid gap-3 sm:hidden">
              {shownMembers.map((member) => {
                const paidMonths = paidCountFor(member.id);
                return (
                  <div
                    key={member.id}
                    className="gmpc-card gmpc-card-hover p-4"
                  >
                    <div className="flex items-center justify-between gap-2">
                      <p className="truncate font-semibold">
                        {member.full_name}
                      </p>
                      <span
                        className={`shrink-0 rounded-full px-2 py-0.5 text-sm font-semibold ${
                          paidMonths === 12
                            ? "bg-green-100 text-green-700"
                            : "bg-slate-100 text-slate-700"
                        }`}
                      >
                        {paidMonths}/12
                      </span>
                    </div>
                    <p className="gmpc-muted mt-1 text-sm">
                      {member.member_code ?? "Pending ID"}
                      {member.group_name ? ` · ${member.group_name}` : ""}
                    </p>
                  </div>
                );
              })}
              {members.length === 0 && (
                <p className="gmpc-muted">No members registered yet.</p>
              )}
              {members.length > 0 && shownMembers.length === 0 && (
                <p className="gmpc-muted">No member matches that search.</p>
              )}
            </div>
          </div>
        )}

        {tab === "audit" && (
          <div key="audit" className="animate-fade-in">
            <h2 className="text-xl font-semibold">Void / audit log</h2>
            <div className="gmpc-card mt-3 hidden max-h-[60vh] overflow-auto sm:block">
              <table className="gmpc-table">
                <thead>
                  <tr>
                    <th>Member</th>
                    <th>Month</th>
                    <th>Reason</th>
                    <th>Recorded by</th>
                    <th>Updated</th>
                  </tr>
                </thead>
                <tbody>
                  {audit.map((item) => (
                    <tr
                      key={item.id}
                      className="transition hover:bg-white/60"
                    >
                      <td>{nameFor(item.member_id)}</td>
                      <td>{months[item.month - 1] ?? item.month}</td>
                      <td>{item.void_reason ?? "—"}</td>
                      <td>{emailFor(item.recorded_by)}</td>
                      <td>
                        {new Date(item.updated_at).toLocaleDateString()}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
              {audit.length === 0 && (
                <p className="gmpc-muted mt-3">No voided payments on record.</p>
              )}
            </div>
            <div className="mt-3 grid gap-3 sm:hidden">
              {audit.map((item) => (
                <div key={item.id} className="gmpc-card gmpc-card-hover p-4">
                  <p className="font-semibold">{nameFor(item.member_id)}</p>
                  <p className="gmpc-muted mt-1 text-sm">
                    {months[item.month - 1] ?? item.month} · {item.void_reason ?? "—"}
                  </p>
                  <p className="gmpc-muted mt-1 text-sm">
                    {emailFor(item.recorded_by)} ·{" "}
                    {new Date(item.updated_at).toLocaleDateString()}
                  </p>
                </div>
              ))}
              {audit.length === 0 && (
                <p className="gmpc-muted">No voided payments on record.</p>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
