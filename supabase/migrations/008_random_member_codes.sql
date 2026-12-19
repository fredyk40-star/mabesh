-- =====================================================================
-- GMPC Welfare — Generate random eight-digit member codes
-- Run after 007_harden_function_grants.sql.
--
-- Existing member codes are intentionally left unchanged. New member rows
-- receive a random code, with allocation serialized to avoid concurrent
-- registrations choosing the same available code.
-- =====================================================================

CREATE OR REPLACE FUNCTION public.gmpc_generate_member_code()
RETURNS TEXT
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  candidate TEXT;
  attempts INTEGER := 0;
BEGIN
  PERFORM pg_advisory_xact_lock(1379801411, 1);

  LOOP
    attempts := attempts + 1;
    IF attempts > 1000 THEN
      RAISE EXCEPTION 'Unable to generate a unique GMPC member code';
    END IF;

    candidate := 'GMPC-' ||
      LPAD(FLOOR(random() * 100000000)::BIGINT::TEXT, 8, '0');

    IF NOT EXISTS (
      SELECT 1
      FROM public.members
      WHERE member_code = candidate
    ) THEN
      RETURN candidate;
    END IF;
  END LOOP;
END;
$$;

REVOKE ALL ON FUNCTION public.gmpc_generate_member_code() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_generate_member_code()
  TO authenticated, service_role;

ALTER TABLE public.members
  ALTER COLUMN member_code
  SET DEFAULT public.gmpc_generate_member_code();
