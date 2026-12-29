# Autism Support Companion

A calming, sensory-friendly Flutter mobile application designed around the Stitch Material You design system for individuals on the autism spectrum, their caregivers, and therapists.

## Features Implemented
- **Dual Portal & Visual Login:** Splash Portal Selection, Caregiver Registration (on child's behalf), Caregiver Login, Password Recovery, and Child Picture/Shape Visual Login with Text-to-Speech prompt.
- **AAC Communication Board:** Sentence-strip builder with Text-to-Speech (`Speak`, `Undo`, `Clear`), Categories (Basic Needs, Food & Drinks, Feelings, Places, People, Fun & Toys), and Custom AAC Card Creator (photo picker + voice preview).
- **Visual Routines & Step-by-Step Tasks:** Today's Visual Routine, step-by-step illustrated task guide (e.g. Wash Hands), Positive Reinforcement star celebrations, and PIN-gated Caregiver Routine Builder.
- **Calm Corner & Emotional Regulation:** Guided 4-4-4 Breathing Circle, offline multi-track Ambient Soundscapes mixer (Gentle Rain, Ocean Breeze, Pink Noise, Humming Fan) with volume & sleep timer, Sensory Bubble Popper, Visual Mood Check-In, De-escalation Coping Cards, and Caregiver Mood & Incident Log with therapist summary.
- **Social Skills & Early Learning:** Interactive Social Scenario Simulations, Early Learning flashcards (Alphabets, Numbers, Shapes with TTS), bilingual Parents Guidance (English & اردو), and Autism/AAC FAQ.
- **Accessibility & Sensitivity Controls:** Live-scaled `Lexend` font size, High Contrast mode, TTS voice rate, Reduce Screen Motion, Mute Sound Effects, and Text-Only interface mode.

## Supabase Database Setup
1. Create a new Supabase project at https://supabase.com.
2. Open the **SQL Editor** in your Supabase dashboard and run [supabase/schema.sql](supabase/schema.sql).
   This creates all tables (`profiles`, `child_profiles`, `aac_cards`, `routines`, `routine_tasks`, `mood_incident_logs`, `social_scenarios`, `social_training_progress`, `sensory_resources`), Row-Level Security (RLS) policies, Storage buckets (`avatars`, `aac-media`), and seed data.
3. Run the app with your Supabase credentials:
   ```bash
   flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
   ```
   If run without `--dart-define`, the app runs in **Offline-First Local Mode** using `SharedPreferences`.
