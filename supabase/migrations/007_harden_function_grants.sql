-- =====================================================================
-- GMPC Welfare — Security hardening: staff RPC authorisation & grants
-- Run after 006_member_profile_fields.sql.
--
-- Fixes two issues in the existing role helpers / staff RPC:
-- 1. gmpc_current_role() returns NULL for anonymous or non-staff callers,
--    so `NOT (gmpc_is_treasurer() OR gmpc_is_volunteer())` evaluated to
--    NULL and skipped the RAISE in gmpc_staff_register_member().
-- 2. Supabase default function privileges can leave EXECUTE on anon even
--    after REVOKE ... FROM PUBLIC; revoke anon explicitly.
-- =====================================================================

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
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT COALESCE(public.gmpc_current_role() = 'treasurer', false);
$$;

CREATE OR REPLACE FUNCTION public.gmpc_is_volunteer()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT COALESCE(public.gmpc_current_role() = 'volunteer', false);
$$;

CREATE OR REPLACE FUNCTION public.gmpc_is_oversight()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT COALESCE(public.gmpc_current_role() = 'oversight', false);
$$;

REVOKE ALL ON FUNCTION public.gmpc_current_role() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.gmpc_is_treasurer() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.gmpc_is_volunteer() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.gmpc_is_oversight() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.gmpc_current_role() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_is_treasurer() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_is_volunteer() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_is_oversight() TO authenticated;

-- Recreate the staff registration RPC with a NULL-safe authorisation check.
CREATE OR REPLACE FUNCTION public.gmpc_staff_register_member(
  p_full_name TEXT,
  p_phone TEXT DEFAULT NULL,
  p_group_name TEXT DEFAULT NULL,
  p_email TEXT DEFAULT NULL,
  p_gender TEXT DEFAULT NULL,
  p_date_of_birth DATE DEFAULT NULL,
  p_residential_address TEXT DEFAULT NULL,
  p_emergency_contact_name TEXT DEFAULT NULL,
  p_emergency_contact_phone TEXT DEFAULT NULL,
  p_membership_start_date DATE DEFAULT NULL,
  p_occupation TEXT DEFAULT NULL,
  p_marital_status TEXT DEFAULT NULL,
  p_next_of_kin_name TEXT DEFAULT NULL,
  p_next_of_kin_phone TEXT DEFAULT NULL,
  p_national_id TEXT DEFAULT NULL,
  p_consent_given BOOLEAN DEFAULT false,
  p_membership_type TEXT DEFAULT 'member'
)
RETURNS TABLE (id UUID, member_code TEXT)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  new_id UUID;
  new_code TEXT;
  v_type TEXT := COALESCE(NULLIF(BTRIM(p_membership_type), ''), 'member');
  v_consent BOOLEAN := COALESCE(p_consent_given, false);
BEGIN
  IF NOT (
    COALESCE(public.gmpc_is_treasurer(), false)
    OR COALESCE(public.gmpc_is_volunteer(), false)
  ) THEN
    RAISE EXCEPTION 'Not authorised to register members';
  END IF;
  IF NULLIF(BTRIM(p_full_name), '') IS NULL THEN
    RAISE EXCEPTION 'Full name is required';
  END IF;
  IF v_type NOT IN ('member', 'associate') THEN
    RAISE EXCEPTION 'Invalid membership type';
  END IF;

  INSERT INTO public.members (
    full_name, phone, group_name, email, gender, date_of_birth,
    residential_address, emergency_contact_name, emergency_contact_phone,
    membership_start_date, occupation, marital_status, next_of_kin_name,
    next_of_kin_phone, national_id, consent_given, consent_at,
    membership_type, status
  ) VALUES (
    BTRIM(p_full_name),
    NULLIF(BTRIM(p_phone), ''),
    NULLIF(BTRIM(p_group_name), ''),
    NULLIF(BTRIM(p_email), ''),
    NULLIF(BTRIM(p_gender), ''),
    p_date_of_birth,
    NULLIF(BTRIM(p_residential_address), ''),
    NULLIF(BTRIM(p_emergency_contact_name), ''),
    NULLIF(BTRIM(p_emergency_contact_phone), ''),
    p_membership_start_date,
    NULLIF(BTRIM(p_occupation), ''),
    NULLIF(BTRIM(p_marital_status), ''),
    NULLIF(BTRIM(p_next_of_kin_name), ''),
    NULLIF(BTRIM(p_next_of_kin_phone), ''),
    NULLIF(BTRIM(p_national_id), ''),
    v_consent,
    CASE WHEN v_consent THEN now() ELSE NULL END,
    v_type,
    'pending'
  )
  RETURNING members.id, members.member_code INTO new_id, new_code;

  RETURN QUERY SELECT new_id, new_code;
END;
$$;

REVOKE ALL ON FUNCTION public.gmpc_staff_register_member(
  TEXT, TEXT, TEXT, TEXT, TEXT, DATE, TEXT, TEXT, TEXT, DATE,
  TEXT, TEXT, TEXT, TEXT, TEXT, BOOLEAN, TEXT
) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.gmpc_staff_register_member(
  TEXT, TEXT, TEXT, TEXT, TEXT, DATE, TEXT, TEXT, TEXT, DATE,
  TEXT, TEXT, TEXT, TEXT, TEXT, BOOLEAN, TEXT
) TO authenticated;
