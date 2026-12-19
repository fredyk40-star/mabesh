-- =====================================================================
-- GMPC Welfare — Phase 6: Member profile fields, consent, validation
-- Run after 005_registration_guards.sql.
--
-- Adds the high-priority and optional member fields collected during
-- registration, updates the public/volunteer registration RPCs, and adds
-- duplicate name/phone warning helpers.
--
-- Privacy: treasurer_notes is only written by the treasurer app and is not
-- returned by any public/volunteer RPC. national_id is optional — avoid
-- recording Ghana Card numbers unless there is a clear welfare/legal need.
-- =====================================================================

ALTER TABLE public.members
  ADD COLUMN IF NOT EXISTS email TEXT,
  ADD COLUMN IF NOT EXISTS gender TEXT,
  ADD COLUMN IF NOT EXISTS date_of_birth DATE,
  ADD COLUMN IF NOT EXISTS residential_address TEXT,
  ADD COLUMN IF NOT EXISTS emergency_contact_name TEXT,
  ADD COLUMN IF NOT EXISTS emergency_contact_phone TEXT,
  ADD COLUMN IF NOT EXISTS membership_start_date DATE,
  ADD COLUMN IF NOT EXISTS occupation TEXT,
  ADD COLUMN IF NOT EXISTS marital_status TEXT,
  ADD COLUMN IF NOT EXISTS next_of_kin_name TEXT,
  ADD COLUMN IF NOT EXISTS next_of_kin_phone TEXT,
  ADD COLUMN IF NOT EXISTS national_id TEXT,
  ADD COLUMN IF NOT EXISTS consent_given BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS consent_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS membership_type TEXT NOT NULL DEFAULT 'member',
  ADD COLUMN IF NOT EXISTS treasurer_notes TEXT;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'members_gender_check'
  ) THEN
    ALTER TABLE public.members
      ADD CONSTRAINT members_gender_check
      CHECK (gender IS NULL OR gender IN ('Male', 'Female', 'Prefer not to say'));
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'members_marital_status_check'
  ) THEN
    ALTER TABLE public.members
      ADD CONSTRAINT members_marital_status_check
      CHECK (
        marital_status IS NULL OR marital_status IN (
          'Single', 'Married', 'Widowed', 'Divorced', 'Prefer not to say'
        )
      );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'members_membership_type_check'
  ) THEN
    ALTER TABLE public.members
      ADD CONSTRAINT members_membership_type_check
      CHECK (membership_type IN ('member', 'associate'));
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_members_phone ON public.members (phone);
CREATE INDEX IF NOT EXISTS idx_members_name ON public.members (lower(full_name));

-- ---------------------------------------------------------------------
-- Duplicate checks (booleans/JSON only, so anon never reads member data)
-- ---------------------------------------------------------------------

-- Canonical Ghana phone: local 0XXXXXXXXX form.
CREATE OR REPLACE FUNCTION public.gmpc_normalize_phone(p_phone TEXT)
RETURNS TEXT
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT CASE
    WHEN d = '' THEN ''
    WHEN LEFT(d, 3) = '233' AND LENGTH(d) = 12 THEN '0' || SUBSTRING(d FROM 4)
    WHEN LENGTH(d) = 9 THEN '0' || d
    ELSE d
  END
  FROM (
    SELECT REGEXP_REPLACE(COALESCE(p_phone, ''), '\D', '', 'g') AS d
  ) s;
$$;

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
    WHERE LENGTH(public.gmpc_normalize_phone(p_phone)) >= 9
      AND public.gmpc_normalize_phone(phone) =
          public.gmpc_normalize_phone(p_phone)
  );
$$;

CREATE OR REPLACE FUNCTION public.gmpc_name_taken(p_full_name TEXT)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.members
    WHERE LENGTH(REGEXP_REPLACE(BTRIM(COALESCE(p_full_name, '')), '\s+', ' ', 'g')) > 0
      AND LOWER(REGEXP_REPLACE(BTRIM(full_name), '\s+', ' ', 'g')) =
          LOWER(REGEXP_REPLACE(BTRIM(p_full_name), '\s+', ' ', 'g'))
  );
$$;

CREATE OR REPLACE FUNCTION public.gmpc_member_duplicates(
  p_full_name TEXT,
  p_phone TEXT DEFAULT NULL
)
RETURNS JSON
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT json_build_object(
    'phone_taken', public.gmpc_phone_taken(p_phone),
    'name_taken', public.gmpc_name_taken(p_full_name)
  );
$$;

REVOKE ALL ON FUNCTION public.gmpc_normalize_phone(TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.gmpc_phone_taken(TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.gmpc_name_taken(TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.gmpc_member_duplicates(TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_normalize_phone(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_phone_taken(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_name_taken(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.gmpc_member_duplicates(TEXT, TEXT) TO anon, authenticated;

-- ---------------------------------------------------------------------
-- Public registration RPC (extended fields)
-- ---------------------------------------------------------------------

DROP FUNCTION IF EXISTS public.gmpc_register_member(TEXT, TEXT, TEXT, TEXT);
DROP FUNCTION IF EXISTS public.gmpc_register_member(
  TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, DATE, TEXT, TEXT, TEXT, DATE,
  TEXT, TEXT, TEXT, TEXT, TEXT, BOOLEAN, TEXT
);

CREATE OR REPLACE FUNCTION public.gmpc_register_member(
  p_full_name TEXT,
  p_phone TEXT DEFAULT NULL,
  p_group_name TEXT DEFAULT NULL,
  p_photo_url TEXT DEFAULT NULL,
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
  IF NOT public.gmpc_registration_open() THEN
    RAISE EXCEPTION 'Registration is currently closed';
  END IF;
  IF NULLIF(BTRIM(p_full_name), '') IS NULL THEN
    RAISE EXCEPTION 'Full name is required';
  END IF;
  IF v_type NOT IN ('member', 'associate') THEN
    RAISE EXCEPTION 'Invalid membership type';
  END IF;

  INSERT INTO public.members (
    full_name, phone, group_name, photo_url, email, gender, date_of_birth,
    residential_address, emergency_contact_name, emergency_contact_phone,
    membership_start_date, occupation, marital_status, next_of_kin_name,
    next_of_kin_phone, national_id, consent_given, consent_at,
    membership_type, status
  ) VALUES (
    BTRIM(p_full_name),
    NULLIF(BTRIM(p_phone), ''),
    NULLIF(BTRIM(p_group_name), ''),
    NULLIF(BTRIM(p_photo_url), ''),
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

REVOKE ALL ON FUNCTION public.gmpc_register_member(
  TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, DATE, TEXT, TEXT, TEXT, DATE,
  TEXT, TEXT, TEXT, TEXT, TEXT, BOOLEAN, TEXT
) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_register_member(
  TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, DATE, TEXT, TEXT, TEXT, DATE,
  TEXT, TEXT, TEXT, TEXT, TEXT, BOOLEAN, TEXT
) TO anon, authenticated;

-- ---------------------------------------------------------------------
-- Staff (volunteer / treasurer) registration RPC (extended fields)
-- ---------------------------------------------------------------------

DROP FUNCTION IF EXISTS public.gmpc_staff_register_member(TEXT, TEXT, TEXT);
DROP FUNCTION IF EXISTS public.gmpc_staff_register_member(
  TEXT, TEXT, TEXT, TEXT, TEXT, DATE, TEXT, TEXT, TEXT, DATE,
  TEXT, TEXT, TEXT, TEXT, TEXT, BOOLEAN, TEXT
);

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
  IF NOT (public.gmpc_is_treasurer() OR public.gmpc_is_volunteer()) THEN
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
) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.gmpc_staff_register_member(
  TEXT, TEXT, TEXT, TEXT, TEXT, DATE, TEXT, TEXT, TEXT, DATE,
  TEXT, TEXT, TEXT, TEXT, TEXT, BOOLEAN, TEXT
) TO authenticated;
