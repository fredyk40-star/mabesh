-- =====================================================================
-- GMPC Welfare — Monthly welfare reconciliation
-- Run after 008_random_member_codes.sql.
-- =====================================================================

CREATE TABLE IF NOT EXISTS public.welfare_reconciliations (
  year             INT NOT NULL CHECK (year BETWEEN 2000 AND 2100),
  month            INT NOT NULL CHECK (month BETWEEN 1 AND 12),
  recorded_total   NUMERIC(12, 2) NOT NULL DEFAULT 0,
  counted_cash     NUMERIC(12, 2) NOT NULL DEFAULT 0,
  counted_momo     NUMERIC(12, 2) NOT NULL DEFAULT 0,
  counted_other    NUMERIC(12, 2) NOT NULL DEFAULT 0,
  counted_total    NUMERIC(12, 2) NOT NULL DEFAULT 0,
  difference       NUMERIC(12, 2) NOT NULL DEFAULT 0,
  note             TEXT,
  status           TEXT NOT NULL DEFAULT 'reconciled'
                   CHECK (status IN ('reconciled', 'pending')),
  reconciled_by    UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  reconciled_at    TIMESTAMPTZ,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (year, month)
);

CREATE INDEX IF NOT EXISTS idx_welfare_reconciliations_year
  ON public.welfare_reconciliations (year DESC, month DESC);

DROP TRIGGER IF EXISTS gmpc_reconciliations_updated_at ON public.welfare_reconciliations;
CREATE TRIGGER gmpc_reconciliations_updated_at
  BEFORE UPDATE ON public.welfare_reconciliations
  FOR EACH ROW EXECUTE FUNCTION public.gmpc_set_updated_at();

ALTER TABLE public.welfare_reconciliations ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS reconciliations_treasurer_select ON public.welfare_reconciliations;
CREATE POLICY reconciliations_treasurer_select ON public.welfare_reconciliations
  FOR SELECT USING (public.gmpc_is_treasurer() OR public.gmpc_is_oversight());

DROP POLICY IF EXISTS reconciliations_treasurer_insert ON public.welfare_reconciliations;
CREATE POLICY reconciliations_treasurer_insert ON public.welfare_reconciliations
  FOR INSERT WITH CHECK (public.gmpc_is_treasurer());

DROP POLICY IF EXISTS reconciliations_treasurer_update ON public.welfare_reconciliations;
CREATE POLICY reconciliations_treasurer_update ON public.welfare_reconciliations
  FOR UPDATE USING (public.gmpc_is_treasurer())
  WITH CHECK (public.gmpc_is_treasurer());
