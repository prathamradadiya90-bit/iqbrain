-- KnowIQ? v3.0 Core Supabase PostgreSQL Schema (Section 18.3)
-- Privacy-by-design: nicknames only (no real names), age-band flags,
-- contextual-only ad logs without personal identifiers, and offline plausibility checks.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Profiles
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  nickname TEXT NOT NULL DEFAULT 'Explorer',
  age_band TEXT NOT NULL DEFAULT 'unknown' CHECK (age_band IN ('unknown', 'childUnder13', 'teen13To17', 'adult18Plus', 'adult50Plus')),
  age_mode TEXT NOT NULL DEFAULT 'explorer',
  interface_lang TEXT NOT NULL DEFAULT 'en',
  question_lang TEXT NOT NULL DEFAULT 'en',
  motivation TEXT NOT NULL DEFAULT 'focus',
  daily_minutes SMALLINT NOT NULL DEFAULT 2 CHECK (daily_minutes BETWEEN 1 AND 3),
  comfort_mode BOOLEAN NOT NULL DEFAULT FALSE,
  parent_link_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  parent_consent_granted BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Generators Registry
CREATE TABLE IF NOT EXISTS generators (
  name TEXT PRIMARY KEY,
  version TEXT NOT NULL DEFAULT '3.0',
  field_id SMALLINT NOT NULL CHECK (field_id BETWEEN 1 AND 9),
  parameters JSONB NOT NULL DEFAULT '{}'::jsonb,
  active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 3. Reviewed Question Bank Items (9 fields x 300 = 2,700+)
CREATE TABLE IF NOT EXISTS items (
  id TEXT PRIMARY KEY,
  field_id SMALLINT NOT NULL CHECK (field_id BETWEEN 1 AND 9),
  mechanic TEXT NOT NULL,
  tier SMALLINT NOT NULL CHECK (tier BETWEEN 1 AND 3), -- 1=Easy, 2=Medium, 3=Hard
  sub_band SMALLINT NOT NULL DEFAULT 1 CHECK (sub_band BETWEEN 1 AND 3),
  elo_rating DOUBLE PRECISION NOT NULL DEFAULT 1150.0,
  irt_a DOUBLE PRECISION NOT NULL DEFAULT 1.2,
  irt_b DOUBLE PRECISION NOT NULL DEFAULT 0.0,
  age_modes TEXT[] NOT NULL DEFAULT ARRAY['teen', 'adult', 'comfort50Plus'],
  language TEXT NOT NULL DEFAULT 'en',
  reviewer TEXT NOT NULL DEFAULT 'reviewed_v3',
  status TEXT NOT NULL DEFAULT 'published' CHECK (status IN ('draft', 'review', 'pilot', 'published', 'retired')),
  generator_name TEXT REFERENCES generators(name),
  payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Per-Field Hidden Elo Ratings (9 rows per profile)
CREATE TABLE IF NOT EXISTS field_ratings (
  profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  field_id SMALLINT NOT NULL CHECK (field_id BETWEEN 1 AND 9),
  elo_rating DOUBLE PRECISION NOT NULL DEFAULT 1150.0,
  answer_count INTEGER NOT NULL DEFAULT 0,
  consecutive_wrong SMALLINT NOT NULL DEFAULT 0,
  recent_20 BOOLEAN[] NOT NULL DEFAULT ARRAY[]::BOOLEAN[],
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (profile_id, field_id)
);

-- 5. Sessions & Attempts (with offline signed timestamp & plausibility flag)
CREATE TABLE IF NOT EXISTS sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  session_type TEXT NOT NULL DEFAULT 'daily', -- starter, daily, daily_puzzle, review, monthly
  total_items SMALLINT NOT NULL,
  correct_items SMALLINT NOT NULL,
  device_date DATE NOT NULL,
  is_offline_sync BOOLEAN NOT NULL DEFAULT FALSE,
  plausible_for_league BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
  profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  item_id TEXT NOT NULL,
  seed INTEGER NOT NULL DEFAULT 0,
  selected_answer TEXT,
  is_correct BOOLEAN NOT NULL,
  response_ms INTEGER NOT NULL DEFAULT 0,
  device_timestamp TIMESTAMPTZ NOT NULL,
  synced_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Streaks, Freezes, Tries & Plus Hearts
CREATE TABLE IF NOT EXISTS streaks_and_tries (
  profile_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
  streak_count INTEGER NOT NULL DEFAULT 0,
  freezes SMALLINT NOT NULL DEFAULT 1 CHECK (freezes BETWEEN 0 AND 2),
  paused_until TIMESTAMPTZ,
  streak_broken_at TIMESTAMPTZ,
  tries_used_today SMALLINT NOT NULL DEFAULT 0,
  extra_tries_today SMALLINT NOT NULL DEFAULT 0,
  hearts_balance SMALLINT NOT NULL DEFAULT 5,
  last_active_date DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 7. Contextual Ads Log (Strictly NO personal identifiers; age band & cap counters only)
CREATE TABLE IF NOT EXISTS ads_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ad_type TEXT NOT NULL CHECK (ad_type IN ('after_session', 'rewarded_extra_try')),
  age_band TEXT NOT NULL,
  is_contextual BOOLEAN NOT NULL DEFAULT TRUE,
  shown_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. Item Health & User Question Reports
CREATE TABLE IF NOT EXISTS reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  item_id TEXT NOT NULL,
  generator_name TEXT,
  seed INTEGER,
  reason TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'reviewing', 'resolved')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. Entitlements (Free vs Plus)
CREATE TABLE IF NOT EXISTS entitlements (
  profile_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
  plan TEXT NOT NULL DEFAULT 'free' CHECK (plan IN ('free', 'plus_monthly', 'plus_yearly', 'family')),
  renews_at TIMESTAMPTZ,
  store_platform TEXT,
  receipt_state TEXT NOT NULL DEFAULT 'none',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
