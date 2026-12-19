-- =====================================================================
-- GMPC Web Portal — Phase 4 registration guard
-- Run after 004_payment_notes.sql.
--
-- Lets the public and volunteer forms warn about a phone number that is
-- already registered. The function returns ONLY a boolean, so anonymous
-- users still get no read access to member data.
-- =====================================================================

CREATE OR REPLACE FUNCTION public.gmpc_phone_taken(p_phone TEXT)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.members
    WHERE p_phone IS NOT NULL
      -- Ignore formatting: compare digits only, and only for real numbers.
      AND LENGTH(REGEXP_REPLACE(BTRIM(p_phone), '\D', '', 'g')) >= 7
      AND REGEXP_REPLACE(COALESCE(phone, ''), '\D', '', 'g')
          = REGEXP_REPLACE(BTRIM(p_phone), '\D', '', 'g')
  );
$$;

REVOKE ALL ON FUNCTION public.gmpc_phone_taken(TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_phone_taken(TEXT) TO anon, authenticated;

-- =====================================================================
-- The forms treat a missing function as "unknown" and still submit, so
-- this migration is optional: apply it to switch the duplicate-phone
-- warning on. It never blocks a registration on its own.
-- =====================================================================
