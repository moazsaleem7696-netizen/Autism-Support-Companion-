-- ============================================================================
-- Autism Support Companion — Supabase PostgreSQL Schema & Seed Data
-- Compatible with Supabase (PostgreSQL 15+, Auth, Storage, Row-Level Security)
-- ============================================================================

-- 1. Extensions
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Custom Enums
DO $$ BEGIN
  CREATE TYPE public.user_role AS ENUM ('caregiver', 'therapist');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.aac_category AS ENUM (
    'basic_needs',
    'feelings',
    'food_drink',
    'places',
    'people',
    'fun_toys',
    'custom'
  );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.mood_type AS ENUM (
    'happy_calm',
    'energetic_silly',
    'sad_tired',
    'overwhelmed_anxious',
    'angry_mad'
  );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.sound_sensitivity_level AS ENUM ('low', 'medium', 'high');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.routine_period AS ENUM ('morning', 'afternoon', 'evening', 'custom');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- 3. Helper Function for updated_at timestamps
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 4. Caregiver / Therapist Profiles (extends auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL DEFAULT '',
  email TEXT NOT NULL DEFAULT '',
  role public.user_role NOT NULL DEFAULT 'caregiver',
  phone TEXT NOT NULL DEFAULT '',
  address TEXT NOT NULL DEFAULT '',
  preferred_language TEXT NOT NULL DEFAULT 'en' CHECK (preferred_language IN ('en', 'ur')),
  caregiver_pin TEXT NOT NULL DEFAULT '1234',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_profiles_updated_at ON public.profiles;
CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Automatically create profile row on Supabase Auth signup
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

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 5. Child Profiles (Caregiver registers & manages on child's behalf)
CREATE TABLE IF NOT EXISTS public.child_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  caregiver_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  age INTEGER NOT NULL DEFAULT 7 CHECK (age BETWEEN 1 AND 99),
  avatar_key TEXT NOT NULL DEFAULT 'bear',
  avatar_url TEXT,
  visual_login_sequence TEXT[] NOT NULL DEFAULT ARRAY['circle', 'triangle', 'star'],
  communication_level TEXT NOT NULL DEFAULT 'AAC Visual Board (3x4 Grid)',
  communication_needs TEXT NOT NULL DEFAULT 'Visual AAC supports and gentle TTS',
  sound_sensitivity public.sound_sensitivity_level NOT NULL DEFAULT 'high',
  visual_contrast INTEGER NOT NULL DEFAULT 3 CHECK (visual_contrast BETWEEN 1 AND 5),
  motion_tolerance INTEGER NOT NULL DEFAULT 1 CHECK (motion_tolerance BETWEEN 1 AND 3),
  dietary_preferences TEXT[] NOT NULL DEFAULT ARRAY['Apple Slices', 'Gluten-Free', 'Cool Water'],
  sensitivities TEXT[] NOT NULL DEFAULT ARRAY['Loud sounds', 'Bright lights', 'Sudden transitions'],
  emergency_contact_name TEXT NOT NULL DEFAULT 'Guardian',
  emergency_contact_phone TEXT NOT NULL DEFAULT '',
  -- Accessibility Controls (UC-09)
  font_scale DOUBLE PRECISION NOT NULL DEFAULT 1.0 CHECK (font_scale BETWEEN 0.8 AND 1.5),
  high_contrast BOOLEAN NOT NULL DEFAULT FALSE,
  tts_rate DOUBLE PRECISION NOT NULL DEFAULT 0.48 CHECK (tts_rate BETWEEN 0.25 AND 1.0),
  reduce_motion BOOLEAN NOT NULL DEFAULT TRUE,
  mute_sfx BOOLEAN NOT NULL DEFAULT FALSE,
  prefer_text_interface BOOLEAN NOT NULL DEFAULT FALSE,
  -- Positive Reinforcement Stars
  reward_stars INTEGER NOT NULL DEFAULT 0 CHECK (reward_stars >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_child_profiles_caregiver ON public.child_profiles(caregiver_id);

DROP TRIGGER IF EXISTS trg_child_profiles_updated_at ON public.child_profiles;
CREATE TRIGGER trg_child_profiles_updated_at
  BEFORE UPDATE ON public.child_profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 6. AAC Communication Cards (Global Defaults + Child-Custom Cards)
CREATE TABLE IF NOT EXISTS public.aac_cards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id UUID REFERENCES public.child_profiles(id) ON DELETE CASCADE,
  category public.aac_category NOT NULL DEFAULT 'basic_needs',
  label TEXT NOT NULL,
  tts_phrase TEXT NOT NULL,
  icon_name TEXT NOT NULL DEFAULT 'chat_bubble',
  image_url TEXT,
  custom_audio_url TEXT,
  is_custom BOOLEAN NOT NULL DEFAULT FALSE,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_aac_cards_child_cat ON public.aac_cards(child_id, category);

-- 7. Visual Routines & Step-by-Step Tasks (UC-06)
CREATE TABLE IF NOT EXISTS public.routines (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id UUID NOT NULL REFERENCES public.child_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  period public.routine_period NOT NULL DEFAULT 'morning',
  days_of_week TEXT[] NOT NULL DEFAULT ARRAY['M', 'T', 'W', 'T2', 'F'],
  alert_mode TEXT NOT NULL DEFAULT 'gentle_chime' CHECK (alert_mode IN ('gentle_chime', 'haptic_only', 'silent')),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_routines_child ON public.routines(child_id);

DROP TRIGGER IF EXISTS trg_routines_updated_at ON public.routines;
CREATE TRIGGER trg_routines_updated_at
  BEFORE UPDATE ON public.routines
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.routine_tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  routine_id UUID NOT NULL REFERENCES public.routines(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  icon_name TEXT NOT NULL DEFAULT 'task_alt',
  duration_minutes INTEGER NOT NULL DEFAULT 5 CHECK (duration_minutes >= 1),
  scheduled_time TEXT NOT NULL DEFAULT '08:00 AM',
  reminder_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  completed_at TIMESTAMPTZ,
  reward_stars INTEGER NOT NULL DEFAULT 1,
  sort_order INTEGER NOT NULL DEFAULT 0,
  steps JSONB NOT NULL DEFAULT '[]'::JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_routine_tasks_routine ON public.routine_tasks(routine_id, sort_order);

-- 8. Mood Check-Ins & Caregiver Incident Logs (UC-08)
CREATE TABLE IF NOT EXISTS public.mood_incident_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id UUID NOT NULL REFERENCES public.child_profiles(id) ON DELETE CASCADE,
  mood public.mood_type NOT NULL,
  trigger_title TEXT NOT NULL DEFAULT '',
  coping_strategy TEXT NOT NULL DEFAULT '',
  notes TEXT NOT NULL DEFAULT '',
  logged_by TEXT NOT NULL DEFAULT 'child' CHECK (logged_by IN ('child', 'caregiver')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_mood_logs_child_created ON public.mood_incident_logs(child_id, created_at DESC);

-- 9. Social Skills Scenarios & Progress (UC-07)
CREATE TABLE IF NOT EXISTS public.social_scenarios (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  subtitle TEXT NOT NULL DEFAULT '',
  duration_minutes INTEGER NOT NULL DEFAULT 3,
  icon_name TEXT NOT NULL DEFAULT 'handshake',
  category TEXT NOT NULL DEFAULT 'interaction',
  prompt TEXT NOT NULL,
  options JSONB NOT NULL DEFAULT '[]'::JSONB,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.social_training_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id UUID NOT NULL REFERENCES public.child_profiles(id) ON DELETE CASCADE,
  scenario_id UUID NOT NULL REFERENCES public.social_scenarios(id) ON DELETE CASCADE,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  stars_earned INTEGER NOT NULL DEFAULT 0,
  last_practiced_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (child_id, scenario_id)
);

-- 10. Sensory Resources, Ambient Sounds & Bilingual Parent Guidance (UC-04)
CREATE TABLE IF NOT EXISTS public.sensory_resources (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  resource_type TEXT NOT NULL CHECK (resource_type IN ('ambient_sound', 'breathing', 'guidance', 'faq', 'learning')),
  title TEXT NOT NULL,
  subtitle TEXT NOT NULL DEFAULT '',
  language TEXT NOT NULL DEFAULT 'en' CHECK (language IN ('en', 'ur', 'all')),
  media_url TEXT,
  duration_seconds INTEGER NOT NULL DEFAULT 0,
  metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- ============================================================================
-- 11. Row-Level Security (RLS) Policies
-- ============================================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.child_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.aac_cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.routines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.routine_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mood_incident_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.social_scenarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.social_training_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sensory_resources ENABLE ROW LEVEL SECURITY;

-- Profiles: users manage only their own row
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
CREATE POLICY "Users can view own profile" ON public.profiles
  FOR SELECT USING (auth.uid() = id);
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
CREATE POLICY "Users can insert own profile" ON public.profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- Child profiles: caregivers manage their own children
DROP POLICY IF EXISTS "Caregivers manage own children" ON public.child_profiles;
CREATE POLICY "Caregivers manage own children" ON public.child_profiles
  FOR ALL USING (auth.uid() = caregiver_id)
  WITH CHECK (auth.uid() = caregiver_id);

-- AAC cards: everyone can read global defaults (child_id IS NULL); caregivers manage their child's cards
DROP POLICY IF EXISTS "Read global and own AAC cards" ON public.aac_cards;
CREATE POLICY "Read global and own AAC cards" ON public.aac_cards
  FOR SELECT USING (
    child_id IS NULL OR
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = aac_cards.child_id AND cp.caregiver_id = auth.uid())
  );
DROP POLICY IF EXISTS "Manage own child AAC cards" ON public.aac_cards;
CREATE POLICY "Manage own child AAC cards" ON public.aac_cards
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = aac_cards.child_id AND cp.caregiver_id = auth.uid())
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = aac_cards.child_id AND cp.caregiver_id = auth.uid())
  );

-- Routines & tasks: scoped via child_profiles.caregiver_id
DROP POLICY IF EXISTS "Caregivers manage child routines" ON public.routines;
CREATE POLICY "Caregivers manage child routines" ON public.routines
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = routines.child_id AND cp.caregiver_id = auth.uid())
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = routines.child_id AND cp.caregiver_id = auth.uid())
  );

DROP POLICY IF EXISTS "Caregivers manage routine tasks" ON public.routine_tasks;
CREATE POLICY "Caregivers manage routine tasks" ON public.routine_tasks
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM public.routines r
      JOIN public.child_profiles cp ON cp.id = r.child_id
      WHERE r.id = routine_tasks.routine_id AND cp.caregiver_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.routines r
      JOIN public.child_profiles cp ON cp.id = r.child_id
      WHERE r.id = routine_tasks.routine_id AND cp.caregiver_id = auth.uid()
    )
  );

-- Mood incident logs
DROP POLICY IF EXISTS "Caregivers manage child mood logs" ON public.mood_incident_logs;
CREATE POLICY "Caregivers manage child mood logs" ON public.mood_incident_logs
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = mood_incident_logs.child_id AND cp.caregiver_id = auth.uid())
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = mood_incident_logs.child_id AND cp.caregiver_id = auth.uid())
  );

-- Social scenarios (public read) & training progress (caregiver scoped)
DROP POLICY IF EXISTS "Public read social scenarios" ON public.social_scenarios;
CREATE POLICY "Public read social scenarios" ON public.social_scenarios
  FOR SELECT USING (TRUE);

DROP POLICY IF EXISTS "Caregivers manage child social progress" ON public.social_training_progress;
CREATE POLICY "Caregivers manage child social progress" ON public.social_training_progress
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = social_training_progress.child_id AND cp.caregiver_id = auth.uid())
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.child_profiles cp WHERE cp.id = social_training_progress.child_id AND cp.caregiver_id = auth.uid())
  );

-- Sensory resources (public read)
DROP POLICY IF EXISTS "Public read sensory resources" ON public.sensory_resources;
CREATE POLICY "Public read sensory resources" ON public.sensory_resources
  FOR SELECT USING (TRUE);

-- ============================================================================
-- 12. Supabase Storage Buckets
-- ============================================================================
INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', FALSE)
ON CONFLICT (id) DO UPDATE SET public = EXCLUDED.public;

INSERT INTO storage.buckets (id, name, public)
VALUES ('aac-media', 'aac-media', FALSE)
ON CONFLICT (id) DO UPDATE SET public = EXCLUDED.public;

-- Avatars: private bucket; each user can only access files inside their own
-- auth.uid() folder (path format: <user_id>/<file_name>).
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
  FOR ALL TO authenticated USING (bucket_id = 'aac-media' AND (storage.foldername(name))[1] = auth.uid()::TEXT)
  WITH CHECK (bucket_id = 'aac-media' AND (storage.foldername(name))[1] = auth.uid()::TEXT);

-- ============================================================================
-- 13. Seed Data (Default AAC Cards, Social Scenarios, Sensory & Guidance)
-- ============================================================================
INSERT INTO public.aac_cards (child_id, category, label, tts_phrase, icon_name, is_custom, sort_order) VALUES
  (NULL, 'basic_needs', 'I want', 'I want', 'pan_tool', FALSE, 1),
  (NULL, 'basic_needs', 'Help', 'Please help me', 'support', FALSE, 2),
  (NULL, 'basic_needs', 'Yes', 'Yes', 'check_circle', FALSE, 3),
  (NULL, 'basic_needs', 'No', 'No, thank you', 'cancel', FALSE, 4),
  (NULL, 'basic_needs', 'Drink', 'I want a drink', 'local_drink', FALSE, 5),
  (NULL, 'basic_needs', 'Food', 'I want food', 'restaurant', FALSE, 6),
  (NULL, 'basic_needs', 'Bathroom', 'I need the bathroom', 'wc', FALSE, 7),
  (NULL, 'basic_needs', 'Tired', 'I feel tired', 'bedtime', FALSE, 8),
  (NULL, 'basic_needs', 'Pain', 'Something hurts', 'healing', FALSE, 9),
  (NULL, 'basic_needs', 'Play', 'I want to play', 'toys', FALSE, 10),
  (NULL, 'basic_needs', 'Go outside', 'I want to go outside', 'park', FALSE, 11),
  (NULL, 'basic_needs', 'All done', 'I am all done', 'task_alt', FALSE, 12),
  (NULL, 'food_drink', 'Water', 'Water', 'water_drop', FALSE, 1),
  (NULL, 'food_drink', 'Milk', 'Milk', 'local_drink', FALSE, 2),
  (NULL, 'food_drink', 'Juice', 'Juice', 'local_bar', FALSE, 3),
  (NULL, 'food_drink', 'Apple', 'Apple slices', 'nutrition', FALSE, 4),
  (NULL, 'food_drink', 'Bread', 'Bread', 'bakery_dining', FALSE, 5),
  (NULL, 'food_drink', 'Warm meal', 'Warm meal', 'ramen_dining', FALSE, 6),
  (NULL, 'food_drink', 'Snack', 'Snack', 'cookie', FALSE, 7),
  (NULL, 'food_drink', 'More', 'More please', 'add_circle', FALSE, 8),
  (NULL, 'places', 'Home', 'Go home', 'home', FALSE, 1),
  (NULL, 'places', 'School', 'School', 'school', FALSE, 2),
  (NULL, 'places', 'Park', 'Park', 'park', FALSE, 3),
  (NULL, 'places', 'Quiet Room', 'Quiet room', 'spa', FALSE, 4),
  (NULL, 'people', 'Mom', 'Mom', 'favorite', FALSE, 1),
  (NULL, 'people', 'Dad', 'Dad', 'face', FALSE, 2),
  (NULL, 'people', 'Teacher', 'Teacher', 'menu_book', FALSE, 3),
  (NULL, 'people', 'Therapist', 'Therapist', 'psychology', FALSE, 4)
ON CONFLICT DO NOTHING;

INSERT INTO public.social_scenarios (title, subtitle, duration_minutes, icon_name, category, prompt, options, sort_order) VALUES
  (
    'Saying Hello & Making Eye Contact',
    'Practice greeting a friend calmly',
    3,
    'waving_hand',
    'greetings',
    'Your friend Maya walks up to you in the morning and smiles. What is a calm, friendly way to respond?',
    '[
      {"id": "a", "label": "Wave gently and say Hello Maya", "hint": "Friendly & calm greeting", "is_positive": true, "feedback": "Wonderful! Waving and saying hello makes friends feel welcome."},
      {"id": "b", "label": "Look away without saying anything", "hint": "May confuse your friend", "is_positive": false, "feedback": "It is okay to feel shy! If talking feels hard, a gentle wave or tapping Hello on your AAC board works great."}
    ]'::JSONB,
    1
  ),
  (
    'Taking Turns Playing Games',
    'Sharing toys and waiting patiently',
    4,
    'extension',
    'sharing',
    'You and Sam are building a tall tower with blocks. Sam asks if he can place the next blue block. What should you do?',
    '[
      {"id": "a", "label": "Share the block and take turns", "hint": "Kind & friendly choice", "is_positive": true, "feedback": "Wonderful! Taking turns lets both friends build together."},
      {"id": "b", "label": "Hide the block and turn away", "hint": "Stops the game", "is_positive": false, "feedback": "Let us try another way. When we take turns, everyone gets to enjoy building together."}
    ]'::JSONB,
    2
  ),
  (
    'When Plans Change Suddenly',
    'Handling unexpected schedule changes',
    3,
    'alt_route',
    'flexibility',
    'It started raining so outdoor play is moved inside today. You feel frustrated. What can help right now?',
    '[
      {"id": "a", "label": "Take 3 slow breaths and pick an indoor game", "hint": "Calm & flexible", "is_positive": true, "feedback": "Great job staying steady! Breathing helps our body adjust when plans change."},
      {"id": "b", "label": "Throw toys on the floor", "hint": "Unsafe choice", "is_positive": false, "feedback": "Changes can feel hard. Try opening Calm Corner or tapping Overwhelmed so your caregiver can help."}
    ]'::JSONB,
    3
  ),
  (
    'Understanding Personal Space',
    'Comfortable distance when talking',
    4,
    'social_distance',
    'boundaries',
    'You want to show your teacher a drawing. How close should you stand?',
    '[
      {"id": "a", "label": "Stand an arm-length away and show the picture", "hint": "Respects personal space", "is_positive": true, "feedback": "Awesome! Standing an arm-length away keeps everyone comfortable."},
      {"id": "b", "label": "Stand right against their face", "hint": "Too close", "is_positive": false, "feedback": "Good try! Giving an arm-length of space helps others see your drawing clearly and comfortably."}
    ]'::JSONB,
    4
  )
ON CONFLICT DO NOTHING;

INSERT INTO public.sensory_resources (resource_type, title, subtitle, language, duration_seconds, metadata, sort_order) VALUES
  ('ambient_sound', 'Gentle Rain', 'Soft window patter', 'all', 900, '{"icon": "rainy", "frequency_hz": 220}'::JSONB, 1),
  ('ambient_sound', 'Ocean Breeze', 'Slow coastal waves', 'all', 900, '{"icon": "waves", "frequency_hz": 174}'::JSONB, 2),
  ('ambient_sound', 'Pink Noise', 'Warm steady frequency', 'all', 1800, '{"icon": "graphic_eq", "frequency_hz": 285}'::JSONB, 3),
  ('ambient_sound', 'Humming Fan', 'Low room hum', 'all', 3600, '{"icon": "mode_fan", "frequency_hz": 136}'::JSONB, 4),
  ('guidance', 'Supporting Sensory Overload at Home', 'Practical environmental adjustments & calm-down corners', 'en', 420, '{"url": "https://www.autismspeaks.org/"}'::JSONB, 1),
  ('guidance', 'Building Visual Routines & AAC Habits', 'Step-by-step guide for parents and therapists', 'en', 360, '{"url": "https://www.hopebridge.com/what-is-autism/"}'::JSONB, 2),
  ('guidance', 'والدین کے لیے رہنمائی: حسی دباؤ میں بچے کی مدد', 'گھر میں پرسکون ماحول اور روزمرہ روٹین بنانے کے طریقے', 'ur', 420, '{"url": "https://www.autism-society.org/"}'::JSONB, 3),
  ('faq', 'What are the early signs of Autism?', 'Differences in social communication, sensory processing, and repetitive routines or focused interests.', 'en', 0, '{}'::JSONB, 1),
  ('faq', 'How can I support my child at home?', 'Create predictable visual routines, use clear literal communication, respect sensory sensitivities, and offer a calm corner.', 'en', 0, '{}'::JSONB, 2),
  ('faq', 'What is AAC and does it delay speech?', 'Augmentative and Alternative Communication (AAC) supports non-speaking or minimally speaking children and actually encourages language growth.', 'en', 0, '{}'::JSONB, 3)
ON CONFLICT DO NOTHING;