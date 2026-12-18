-- =====================================================================
-- GMPC Web Portal — Phase 3 policies
-- Run after 001_gmpc_welfare.sql. Enables the public self-registration
-- page only while welfare_settings.registration_link_active is true.
-- Anonymous users get NO read access to member data: registration goes
-- through a security-definer RPC that returns only the new GMPC code.
-- =====================================================================

-- Public status view: exposes ONLY the on/off flag, never settings amounts.
CREATE OR REPLACE VIEW public.gmpc_registration_status AS
SELECT COALESCE(
  (SELECT registration_link_active
   FROM public.welfare_settings
   ORDER BY year DESC
   LIMIT 1),
  false
) AS registration_link_active;

GRANT SELECT ON public.gmpc_registration_status TO anon, authenticated;

-- Gate used by the RPC and the Storage upload policy.
CREATE OR REPLACE FUNCTION public.gmpc_registration_open()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT COALESCE(
    (SELECT registration_link_active
     FROM public.welfare_settings
     ORDER BY year DESC
     LIMIT 1),
    false
  );
$$;

REVOKE ALL ON FUNCTION public.gmpc_registration_open() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_registration_open() TO anon, authenticated;

-- Registration RPC: inserts a pending member and returns only id + code.
CREATE OR REPLACE FUNCTION public.gmpc_register_member(
  p_full_name TEXT,
  p_phone TEXT DEFAULT NULL,
  p_group_name TEXT DEFAULT NULL,
  p_photo_url TEXT DEFAULT NULL
)
RETURNS TABLE (id UUID, member_code TEXT)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  new_id UUID;
  new_code TEXT;
BEGIN
  IF NOT public.gmpc_registration_open() THEN
    RAISE EXCEPTION 'Registration is currently closed';
  END IF;
  IF NULLIF(BTRIM(p_full_name), '') IS NULL THEN
    RAISE EXCEPTION 'Full name is required';
  END IF;

  INSERT INTO public.members (full_name, phone, group_name, photo_url, status)
  VALUES (
    BTRIM(p_full_name),
    NULLIF(BTRIM(p_phone), ''),
    NULLIF(BTRIM(p_group_name), ''),
    NULLIF(BTRIM(p_photo_url), ''),
    'pending'
  )
  RETURNING members.id, members.member_code INTO new_id, new_code;

  RETURN QUERY SELECT new_id, new_code;
END;
$$;

REVOKE ALL ON FUNCTION public.gmpc_register_member(TEXT, TEXT, TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_register_member(TEXT, TEXT, TEXT, TEXT)
  TO anon, authenticated;

-- Staff (volunteer/treasurer) registration works even when the public link
-- is switched off. It still returns only the new code, never payment data.
CREATE OR REPLACE FUNCTION public.gmpc_staff_register_member(
  p_full_name TEXT,
  p_phone TEXT DEFAULT NULL,
  p_group_name TEXT DEFAULT NULL
)
RETURNS TABLE (id UUID, member_code TEXT)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  new_id UUID;
  new_code TEXT;
BEGIN
  IF NOT (public.gmpc_is_treasurer() OR public.gmpc_is_volunteer()) THEN
    RAISE EXCEPTION 'Not authorised to register members';
  END IF;
  IF NULLIF(BTRIM(p_full_name), '') IS NULL THEN
    RAISE EXCEPTION 'Full name is required';
  END IF;

  INSERT INTO public.members (full_name, phone, group_name, status)
  VALUES (
    BTRIM(p_full_name),
    NULLIF(BTRIM(p_phone), ''),
    NULLIF(BTRIM(p_group_name), ''),
    'pending'
  )
  RETURNING members.id, members.member_code INTO new_id, new_code;

  RETURN QUERY SELECT new_id, new_code;
END;
$$;

REVOKE ALL ON FUNCTION public.gmpc_staff_register_member(TEXT, TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_staff_register_member(TEXT, TEXT, TEXT)
  TO authenticated;

-- Anonymous avatar uploads go to the same PRIVATE bucket; no public read.
DROP POLICY IF EXISTS "public registration uploads member photos" ON storage.objects;
CREATE POLICY "public registration uploads member photos"
ON storage.objects FOR INSERT TO anon
WITH CHECK (
  bucket_id = 'member-photos' AND public.gmpc_registration_open()
);

-- =====================================================================
-- Reminder: the volunteer desk signs in with Supabase Auth and relies on
-- the existing members_volunteer_insert policy from 001. It has no SELECT
-- policy on welfare_payments or welfare_settings, so payment totals,
-- arrears and balances are invisible to that role.
-- =====================================================================
