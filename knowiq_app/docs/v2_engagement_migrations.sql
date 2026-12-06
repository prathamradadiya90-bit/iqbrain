-- KnowIQ? V2.0 Engagement, Quests, Tactile Puzzles, Friend Duels & Collectibles Schema
-- Postgres / Supabase-compatible DDL (ready for backend sync activation).

CREATE TABLE IF NOT EXISTS daily_quest_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  quest_date DATE NOT NULL,
  template_id TEXT NOT NULL,
  current_value INT NOT NULL DEFAULT 0 CHECK (current_value >= 0),
  target_value INT NOT NULL CHECK (target_value > 0),
  rewarded BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, quest_date, template_id)
);

CREATE TABLE IF NOT EXISTS engagement_events (
  event_id TEXT PRIMARY KEY,
  user_id UUID NOT NULL,
  event_type TEXT NOT NULL,
  payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_engagement_events_user_date
  ON engagement_events (user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS reward_transactions (
  tx_id TEXT PRIMARY KEY,
  user_id UUID NOT NULL,
  source TEXT NOT NULL,
  xp_delta INT NOT NULL DEFAULT 0,
  hearts_delta INT NOT NULL DEFAULT 0,
  freezes_delta INT NOT NULL DEFAULT 0,
  hint_tokens_delta INT NOT NULL DEFAULT 0,
  cosmetic_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS tactile_puzzle_attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  puzzle_id TEXT NOT NULL,
  family TEXT NOT NULL,
  seed INT NOT NULL,
  difficulty INT NOT NULL CHECK (difficulty BETWEEN 1 AND 3),
  solved BOOLEAN NOT NULL,
  elapsed_ms INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS friend_challenges (
  challenge_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  challenge_code TEXT NOT NULL UNIQUE,
  creator_user_id UUID NOT NULL,
  opponent_user_id UUID,
  seed INT NOT NULL,
  question_ids JSONB NOT NULL,
  status TEXT NOT NULL DEFAULT 'waiting_opponent'
    CHECK (status IN ('created','waiting_opponent','completed','expired','declined','cancelled')),
  creator_score INT NOT NULL CHECK (creator_score BETWEEN 0 AND 7),
  creator_hints_used INT NOT NULL DEFAULT 0,
  opponent_score INT CHECK (opponent_score BETWEEN 0 AND 7),
  opponent_hints_used INT DEFAULT 0,
  expires_at TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '7 days'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS user_collectibles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  collectible_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('crest','avatarFrame','theme')),
  equipped BOOLEAN NOT NULL DEFAULT FALSE,
  unlocked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, collectible_id)
);
