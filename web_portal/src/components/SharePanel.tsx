"use client";

import { useEffect, useState } from "react";

/// Displays the current registration URL as a scannable QR code and a
/// copyable link. Built locally with `qrcode` — no external QR service.
export function SharePanel() {
  const [url, setUrl] = useState("");
  const [svg, setSvg] = useState("");
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    const current = window.location.origin + "/register";
    let active = true;
    void import("qrcode")
      .then((qr) =>
        qr.toString(current, {
          type: "svg",
          margin: 1,
          width: 220,
          color: { dark: "#0B4DBB", light: "#FFFFFF" },
        }),
      )
      .then((markup) => {
        if (active) {
          setUrl(current);
          setSvg(markup);
        }
      })
      .catch(() => {
        if (active) setUrl(current);
      });
    return () => {
      active = false;
    };
  }, []);

  return (
    <div className="gmpc-card mt-6">
      <h2 className="text-xl font-semibold">Share this link</h2>
      <p className="gmpc-muted mt-2 text-base">
        Show the QR code at camp, or copy the link into a WhatsApp message.
      </p>
      {svg && (
        <div
          className="mt-5 flex justify-center"
          // Generated locally by the qrcode package from our own URL.
          dangerouslySetInnerHTML={{ __html: svg }}
        />
      )}
      {url && (
        <div className="mt-5 flex flex-col gap-3 sm:flex-row">
          <input
            className="gmpc-input"
            readOnly
            value={url}
            aria-label="Registration link"
          />
          <button
            type="button"
            className="gmpc-button gmpc-button-outline"
            onClick={async () => {
              await navigator.clipboard.writeText(url);
              setCopied(true);
            }}
          >
            {copied ? "Copied" : "Copy"}
          </button>
        </div>
      )}
    </div>
  );
}
