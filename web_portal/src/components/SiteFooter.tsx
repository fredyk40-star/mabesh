export function SiteFooter({ width = "max-w-4xl" }: { width?: string }) {
  return (
    <footer className="no-print mt-8 border-t border-gmpc-border bg-white">
      <div className={`mx-auto w-full ${width} px-5 py-6`}>
        <p className="text-sm font-semibold">Gentil Ministry &amp; Prayer Camp</p>
        <p className="gmpc-muted mt-1 text-sm">
          Member details are used only for welfare administration.
        </p>
      </div>
    </footer>
  );
}
