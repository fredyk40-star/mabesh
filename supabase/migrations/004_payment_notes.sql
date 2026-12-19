-- =====================================================================
-- GMPC Welfare — Phase 5 payment notes
-- Run after 003_member_is_active.sql. Payments can carry a short note
-- (for example "paid half now" or "paid by brother").
-- =====================================================================

ALTER TABLE public.welfare_payments
  ADD COLUMN IF NOT EXISTS note TEXT;
