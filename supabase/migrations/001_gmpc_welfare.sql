-- =====================================================================
-- GMPC Welfare Management System — Phase 2 schema
-- Run this in the Supabase SQL editor (or `supabase db push`) before
-- connecting the treasurer app. Safe to re-run: uses IF NOT EXISTS where
-- supported and DO blocks for policies/triggers.
-- =====================================================================

-- Member codes are human-friendly and strictly increasing: GMPC-0001, ...
CREATE SEQUENCE IF NOT EXISTS public.gmpc_member_seq
  START WITH 1
  INCREMENT BY 1
  NO MINVALUE
  NO MAXVALUE
  CACHE 1;

-- ---------------------------------------------------------------------
-- Core tables
-- ---------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.members (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  member_code  TEXT UNIQUE NOT NULL
                 DEFAULT 'GMPC-' || LPAD(nextval('gmpc_member_seq')::TEXT, 4, '0'),
  full_name    TEXT NOT NULL,
  phone        TEXT,
  group_name   TEXT,
  photo_url    TEXT,                -- storage path in the private member-photos bucket
  status       TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('active', 'pending')),
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.welfare_payments (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  member_id       UUID NOT NULL REFERENCES public.members(id) ON DELETE RESTRICT,
  year            INT NOT NULL CHECK (year BETWEEN 2000 AND 2100),
  month           INT NOT NULL CHECK (month BETWEEN 1 AND 12),
  amount          NUMERIC(10, 2) NOT NULL DEFAULT 20,
  status          TEXT NOT NULL DEFAULT 'paid' CHECK (status IN ('paid', 'voided')),
  recorded_by     UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  void_reason     TEXT,
  idempotency_key TEXT UNIQUE NOT NULL,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.staff_users (
  id        UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email     TEXT NOT NULL,
  role      TEXT NOT NULL CHECK (role IN ('treasurer', 'volunteer', 'oversight')),
  is_active BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.welfare_settings (
  year                   INT PRIMARY KEY CHECK (year BETWEEN 2000 AND 2100),
  monthly_amount         NUMERIC(10, 2) NOT NULL DEFAULT 20,
  annual_target          NUMERIC(10, 2) NOT NULL DEFAULT 240,
  carry_over_arrears     BOOLEAN NOT NULL DEFAULT false,
  registration_link_active BOOLEAN NOT NULL DEFAULT true,
  configured_at          TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_welfare_payments_member_year
  ON public.welfare_payments (member_id, year, month);
CREATE INDEX IF NOT EXISTS idx_welfare_payments_year
  ON public.welfare_payments (year);
CREATE INDEX IF NOT EXISTS idx_members_status
  ON public.members (status);

-- ---------------------------------------------------------------------
-- updated_at maintenance
-- ---------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.gmpc_set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS gmpc_members_updated_at ON public.members;
CREATE TRIGGER gmpc_members_updated_at
  BEFORE UPDATE ON public.members
  FOR EACH ROW EXECUTE FUNCTION public.gmpc_set_updated_at();

DROP TRIGGER IF EXISTS gmpc_payments_updated_at ON public.welfare_payments;
CREATE TRIGGER gmpc_payments_updated_at
  BEFORE UPDATE ON public.welfare_payments
  FOR EACH ROW EXECUTE FUNCTION public.gmpc_set_updated_at();

-- ---------------------------------------------------------------------
-- Role helpers. SECURITY DEFINER avoids recursive RLS on staff_users.
-- Change the function owner to postgres if Supabase complains.
-- ---------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.gmpc_current_role()
RETURNS TEXT
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT role
  FROM public.staff_users
  WHERE id = auth.uid() AND is_active = true
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.gmpc_is_treasurer()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$ SELECT public.gmpc_current_role() = 'treasurer'; $$;

CREATE OR REPLACE FUNCTION public.gmpc_is_volunteer()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$ SELECT public.gmpc_current_role() = 'volunteer'; $$;

CREATE OR REPLACE FUNCTION public.gmpc_is_oversight()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$ SELECT public.gmpc_current_role() = 'oversight'; $$;

REVOKE ALL ON FUNCTION public.gmpc_current_role() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.gmpc_is_treasurer() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.gmpc_is_volunteer() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.gmpc_is_oversight() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_current_role() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_is_treasurer() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_is_volunteer() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_is_oversight() TO authenticated;

-- ---------------------------------------------------------------------
-- Row-Level Security
-- treasurer  : full read/write on members, payments and settings
-- volunteer  : INSERT members only — no payment or settings access
-- oversight  : SELECT only on members, payments and settings
-- ---------------------------------------------------------------------

ALTER TABLE public.members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.welfare_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.staff_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.welfare_settings ENABLE ROW LEVEL SECURITY;

-- members
DROP POLICY IF EXISTS members_treasurer_all ON public.members;
CREATE POLICY members_treasurer_all ON public.members
  FOR ALL TO authenticated USING (public.gmpc_is_treasurer())
  WITH CHECK (public.gmpc_is_treasurer());

DROP POLICY IF EXISTS members_volunteer_insert ON public.members;
CREATE POLICY members_volunteer_insert ON public.members
  FOR INSERT TO authenticated WITH CHECK (public.gmpc_is_volunteer());

DROP POLICY IF EXISTS members_oversight_select ON public.members;
CREATE POLICY members_oversight_select ON public.members
  FOR SELECT TO authenticated USING (public.gmpc_is_oversight());

-- welfare_payments (volunteers deliberately have no policy here)
DROP POLICY IF EXISTS payments_treasurer_all ON public.welfare_payments;
CREATE POLICY payments_treasurer_all ON public.welfare_payments
  FOR ALL TO authenticated USING (public.gmpc_is_treasurer())
  WITH CHECK (public.gmpc_is_treasurer());

DROP POLICY IF EXISTS payments_oversight_select ON public.welfare_payments;
CREATE POLICY payments_oversight_select ON public.welfare_payments
  FOR SELECT TO authenticated USING (public.gmpc_is_oversight());

-- welfare_settings (volunteers deliberately have no policy here)
DROP POLICY IF EXISTS settings_treasurer_all ON public.welfare_settings;
CREATE POLICY settings_treasurer_all ON public.welfare_settings
  FOR ALL TO authenticated USING (public.gmpc_is_treasurer())
  WITH CHECK (public.gmpc_is_treasurer());

DROP POLICY IF EXISTS settings_oversight_select ON public.welfare_settings;
CREATE POLICY settings_oversight_select ON public.welfare_settings
  FOR SELECT TO authenticated USING (public.gmpc_is_oversight());

-- staff_users: staff may see their own record; oversight sees all.
DROP POLICY IF EXISTS staff_self_select ON public.staff_users;
CREATE POLICY staff_self_select ON public.staff_users
  FOR SELECT TO authenticated
  USING (id = auth.uid() OR public.gmpc_is_oversight() OR public.gmpc_is_treasurer());

-- ---------------------------------------------------------------------
-- Private Storage bucket for member photos
-- ---------------------------------------------------------------------
-- IMPORTANT: create the bucket as PRIVATE (public = false). The app uploads
-- to a path like `<member-uuid>.jpg` and stores that path in members.photo_url.
-- Treasure/oversight resolve a temporary display URL with createSignedUrl().
--
-- Run this block in the SQL editor:
--
--   INSERT INTO storage.buckets (id, name, public)
--   VALUES ('member-photos', 'member-photos', false)
--   ON CONFLICT (id) DO NOTHING;
--
--   CREATE POLICY "treasurer and volunteer upload member photos"
--   ON storage.objects FOR INSERT TO authenticated
--   WITH CHECK (
--     bucket_id = 'member-photos' AND
--     (public.gmpc_is_treasurer() OR public.gmpc_is_volunteer())
--   );
--
--   CREATE POLICY "treasurer and oversight view member photos"
--   ON storage.objects FOR SELECT TO authenticated
--   USING (
--     bucket_id = 'member-photos' AND
--     (public.gmpc_is_treasurer() OR public.gmpc_is_oversight())
--   );
--
--   CREATE POLICY "treasurer update and remove member photos"
--   ON storage.objects FOR ALL TO authenticated
--   USING (bucket_id = 'member-photos' AND public.gmpc_is_treasurer())
--   WITH CHECK (bucket_id = 'member-photos' AND public.gmpc_is_treasurer());
--
-- If the policies above already exist, drop them first with DROP POLICY IF EXISTS.
-- No public read policy must ever be added to this bucket.

-- ---------------------------------------------------------------------
-- Enrol the first treasurer after creating their Auth user:
--   INSERT INTO public.staff_users (id, email, role)
--   VALUES ('<auth-user-uuid>', 'treasurer@gmpc.example', 'treasurer');
-- Volunteers and oversight users are added the same way with their role.
-- =====================================================================
