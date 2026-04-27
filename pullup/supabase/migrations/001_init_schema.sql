-- Enable PostGIS for geospatial queries
CREATE EXTENSION IF NOT EXISTS postgis;

-- ─── profiles ──────────────────────────────────────────────────────────────
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  anonymous_handle TEXT NOT NULL,
  handle_emoji TEXT NOT NULL,
  vibes TEXT[] NOT NULL DEFAULT '{}',
  interest_tags TEXT[] NOT NULL DEFAULT '{}',
  city_id TEXT NOT NULL,
  phone_hash TEXT NOT NULL UNIQUE,
  subscription TEXT NOT NULL DEFAULT 'free' CHECK (subscription IN ('free', 'premium')),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'deleted')),
  report_count INTEGER NOT NULL DEFAULT 0,
  location JSONB,
  geolocation GEOGRAPHY(POINT, 4326),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_active_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_profiles_city ON profiles(city_id);
CREATE INDEX idx_profiles_geolocation ON profiles USING GIST(geolocation);

-- ─── hangouts ──────────────────────────────────────────────────────────────
CREATE TABLE hangouts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  creator_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  description TEXT NOT NULL CHECK (char_length(description) <= 120),
  place_id TEXT NOT NULL,
  place_name TEXT NOT NULL,
  short_name TEXT NOT NULL,
  city_id TEXT NOT NULL,
  geolocation GEOGRAPHY(POINT, 4326) NOT NULL,
  geohash TEXT NOT NULL,
  hangout_time TIMESTAMPTZ NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'full', 'cancelled', 'expired', 'deleted')),
  size TEXT NOT NULL DEFAULT 'open' CHECK (size IN ('duo', 'small', 'medium', 'open')),
  max_capacity INTEGER,
  current_capacity INTEGER NOT NULL DEFAULT 0,
  vibes TEXT[] NOT NULL DEFAULT '{}',
  interest_tag TEXT NOT NULL,
  waitlist_count INTEGER NOT NULL DEFAULT 0,
  chat_id UUID,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_hangouts_city ON hangouts(city_id, status);
CREATE INDEX idx_hangouts_geo ON hangouts USING GIST(geolocation);
CREATE INDEX idx_hangouts_time ON hangouts(hangout_time, status);
CREATE INDEX idx_hangouts_creator ON hangouts(creator_id);

-- ─── hangout_joins ─────────────────────────────────────────────────────────
CREATE TABLE hangout_joins (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  hangout_id UUID NOT NULL REFERENCES hangouts(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  on_waitlist BOOLEAN NOT NULL DEFAULT false,
  UNIQUE(hangout_id, user_id)
);

-- ─── matches ───────────────────────────────────────────────────────────────
CREATE TABLE matches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_a_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  user_b_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  shared_interests TEXT[] NOT NULL DEFAULT '{}',
  shared_vibes TEXT[] NOT NULL DEFAULT '{}',
  compatibility_score NUMERIC(4,3) NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'suggested' CHECK (status IN ('suggested', 'pending', 'mutual', 'passed', 'expired')),
  user_a_action TEXT CHECK (user_a_action IN ('connect', 'pass')),
  user_b_action TEXT CHECK (user_b_action IN ('connect', 'pass')),
  mutual_at TIMESTAMPTZ,
  chat_id UUID,
  expires_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_a_id, user_b_id)
);

CREATE INDEX idx_matches_user_a ON matches(user_a_id, status);
CREATE INDEX idx_matches_user_b ON matches(user_b_id, status);

-- ─── chats ─────────────────────────────────────────────────────────────────
CREATE TABLE chats (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type TEXT NOT NULL CHECK (type IN ('hangout_group', 'match_dm')),
  reference_id UUID NOT NULL,
  participant_ids UUID[] NOT NULL DEFAULT '{}',
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'archived', 'deleted')),
  archived_at TIMESTAMPTZ,
  last_message_at TIMESTAMPTZ,
  message_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ─── messages ──────────────────────────────────────────────────────────────
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  chat_id UUID NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  sender_handle TEXT NOT NULL,
  sender_emoji TEXT NOT NULL,
  content TEXT NOT NULL CHECK (char_length(content) <= 500),
  status TEXT NOT NULL DEFAULT 'sent' CHECK (status IN ('sent', 'delivered', 'read', 'deleted')),
  reply_to_id UUID REFERENCES messages(id),
  flagged BOOLEAN NOT NULL DEFAULT false,
  sent_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_messages_chat ON messages(chat_id, sent_at DESC);
CREATE INDEX idx_messages_flagged ON messages(flagged) WHERE flagged = true;

-- ─── reports ───────────────────────────────────────────────────────────────
CREATE TABLE reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  reported_user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  reported_hangout_id UUID REFERENCES hangouts(id) ON DELETE SET NULL,
  reported_message_id UUID REFERENCES messages(id) ON DELETE SET NULL,
  category TEXT NOT NULL CHECK (category IN ('spam','harassment','inappropriate_content','fake_location','underage_suspicion','other')),
  description TEXT,
  resolved BOOLEAN NOT NULL DEFAULT false,
  resolved_at TIMESTAMPTZ,
  moderator_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ─── notifications ─────────────────────────────────────────────────────────
CREATE TABLE app_notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  type TEXT NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  reference_id UUID,
  read BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_notifications_user ON app_notifications(user_id, read, created_at DESC);
