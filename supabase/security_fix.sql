-- ============================================================================
-- Security fix migration for existing Autism Support Companion databases
-- Run this once in the Supabase SQL editor on databases created with the
-- previous schema. It is safe to run multiple times.
-- ============================================================================

-- 1. Harden auth trigger function search path
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, email)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
    COALESCE(NEW.email, '')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 2. Profiles: prevent users from changing their row id on update
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- 3. Storage: make avatars private and restrict every operation to the
--    authenticated user's own folder (<uid>/<file>).
INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', FALSE)
ON CONFLICT (id) DO UPDATE SET public = FALSE;

INSERT INTO storage.buckets (id, name, public)
VALUES ('aac-media', 'aac-media', FALSE)
ON CONFLICT (id) DO UPDATE SET public = FALSE;

DROP POLICY IF EXISTS "Authenticated users upload avatars" ON storage.objects;
DROP POLICY IF EXISTS "Public read avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users upload own avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users read own avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users update own avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users delete own avatars" ON storage.objects;

CREATE POLICY "Users upload own avatars" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "Users read own avatars" ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "Users update own avatars" ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  )
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "Users delete own avatars" ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

DROP POLICY IF EXISTS "Authenticated users manage own aac media" ON storage.objects;
CREATE POLICY "Authenticated users manage own aac media" ON storage.objects
  FOR ALL TO authenticated
  USING (
    bucket_id = 'aac-media'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  )
  WITH CHECK (
    bucket_id = 'aac-media'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

-- 4. Verify RLS is enabled on every user-data table
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.child_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.aac_cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.routines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.routine_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mood_incident_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.social_training_progress ENABLE ROW LEVEL SECURITY;

-- 5. OPTIONAL cleanup of leaked rows created by the old app bug.
-- The old app copied local/default children (and their routines/logs) into a
-- newly registered account. Review these queries first, then uncomment only if
-- your database actually contains such rows:
--
-- -- See children whose caregiver profile email doesn't look like their data
-- SELECT cp.id, cp.name, cp.caregiver_id, p.email
-- FROM public.child_profiles cp
-- JOIN public.profiles p ON p.id = cp.caregiver_id
-- ORDER BY cp.created_at DESC;
--
-- DELETE FROM public.child_profiles WHERE id = '<duplicate-child-uuid>';
