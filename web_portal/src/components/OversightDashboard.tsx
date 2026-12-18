"use client";

import { useState } from "react";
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
  const setting = settings.find((item) => item.year === year);
  const priorSetting = settings.find((item) => item.year === year - 1);
  const currentPayments = payments.filter((item) => item.year === year);
  const priorPayments = payments.filter((item) => item.year === year - 1);

  const paid = currentPayments.filter((item) => item.status === "paid");
  const collected = paid.reduce((sum, item) => sum + Number(item.amount), 0);
  const target = Number(setting?.annual_target ?? 0);
  const monthly = Number(setting?.monthly_amount ?? 20);

  const priorPaid = priorPayments.filter((item) => item.status === "paid");
  const priorCollected = priorPaid.reduce(
    (sum, item) => sum + Number(item.amount),
    0,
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

  return (
    <div className="w-full">
      <div className="no-print flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold">Oversight Dashboard</h1>
          <p className="gmpc-muted mt-1 text-base">
            Read-only view · signed in as {role}
          </p>
        </div>
        <div className="flex flex-wrap gap-3">
          {years.map((item) => (
            <Link
              key={item}
              href={`/oversight?year=${item}`}
              className={`gmpc-button ${item === year ? "gmpc-button-primary" : "gmpc-button-outline"}`}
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
            Print / Save as PDF
          </button>
        </div>
      </div>

      {notice && <p className="gmpc-muted no-print mt-3">{notice}</p>}

      <div className="mt-6 grid gap-5 sm:grid-cols-3">
        <div className="gmpc-card">
          <p className="gmpc-muted text-base">Collected</p>
          <p className="mt-2 text-2xl font-bold text-gmpc-primary">
            GH₵ {collected.toFixed(2)}
          </p>
          <p className="gmpc-muted mt-1 text-base">
            of GH₵ {target.toFixed(2)} target
          </p>
        </div>
        <div className="gmpc-card">
          <p className="gmpc-muted text-base">Monthly amount</p>
          <p className="mt-2 text-2xl font-bold">GH₵ {monthly.toFixed(2)}</p>
          <p className="gmpc-muted mt-1 text-base">
            {paid.length} paid entries in {year}
          </p>
        </div>
        <div className="gmpc-card">
          <p className="gmpc-muted text-base">
            {setting?.carry_over_arrears ? "Carry-over arrears" : "Fresh start"}
          </p>
          <p className="mt-2 text-2xl font-bold">
            {setting?.carry_over_arrears
              ? `GH₵ ${arrears.toFixed(2)}`
              : "None carried"}
          </p>
          <p className="gmpc-muted mt-1 text-base">
            {year - 1}: {priorPaid.length} paid · GH₵ {priorCollected.toFixed(2)}
          </p>
        </div>
      </div>

      <section className="mt-8">
        <h2 className="text-xl font-semibold">Member payment status — {year}</h2>
        <div className="gmpc-card mt-3 overflow-x-auto">
          <table className="gmpc-table">
            <thead>
              <tr>
                <th>Member</th>
                <th>Code</th>
                <th>Group</th>
                {months.map((month) => (
                  <th key={month}>{month}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {members.map((member) => {
                const memberPayments = currentPayments.filter(
                  (item) => item.member_id === member.id,
                );
                return (
                  <tr key={member.id}>
                    <td>{member.full_name}</td>
                    <td>{member.member_code ?? "Pending ID"}</td>
                    <td>{member.group_name ?? "—"}</td>
                    {months.map((month, index) => {
                      const entry = memberPayments.find(
                        (item) => item.month === index + 1,
                      );
                      return (
                        <td key={month}>
                          {entry?.status === "paid"
                            ? "✓ Paid"
                            : entry?.status === "voided"
                              ? "Void"
                              : "—"}
                        </td>
                      );
                    })}
                  </tr>
                );
              })}
            </tbody>
          </table>
          {members.length === 0 && (
            <p className="gmpc-muted mt-3">No members registered yet.</p>
          )}
        </div>
      </section>

      <section className="mt-8">
        <h2 className="text-xl font-semibold">Void / audit log</h2>
        <div className="gmpc-card mt-3 overflow-x-auto">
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
                <tr key={item.id}>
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
      </section>
    </div>
  );
}
