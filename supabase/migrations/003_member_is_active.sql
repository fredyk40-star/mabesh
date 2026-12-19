-- =====================================================================
-- GMPC Welfare — Phase 4 member archive flag
-- Run after 002_web_portal.sql. The treasurer app can archive a member
-- who leaves. The row and payment history stay in the database; only
-- is_active becomes false.
-- =====================================================================

ALTER TABLE public.members
  ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT true;

CREATE INDEX IF NOT EXISTS idx_members_is_active ON public.members (is_active);
