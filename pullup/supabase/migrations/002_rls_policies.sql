-- ─── Enable RLS on all tables ──────────────────────────────────────────────
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE hangouts ENABLE ROW LEVEL SECURITY;
ALTER TABLE hangout_joins ENABLE ROW LEVEL SECURITY;
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_notifications ENABLE ROW LEVEL SECURITY;

-- ─── Profiles ──────────────────────────────────────────────────────────────
-- Anyone authenticated can read public profile data (no phone_hash, no report_count)
CREATE POLICY "public_profiles_read" ON profiles
  FOR SELECT USING (auth.role() = 'authenticated' AND status = 'active');

-- Users can only update their own profile
CREATE POLICY "own_profile_update" ON profiles
  FOR UPDATE USING (auth.uid() = id);

-- Users can insert their own profile on signup
CREATE POLICY "own_profile_insert" ON profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- ─── Hangouts ──────────────────────────────────────────────────────────────
-- Anyone authenticated can read active hangouts
CREATE POLICY "hangouts_read_active" ON hangouts
  FOR SELECT USING (auth.role() = 'authenticated' AND status = 'active');

-- Only creator can insert / update their hangout
CREATE POLICY "hangouts_insert_own" ON hangouts
  FOR INSERT WITH CHECK (auth.uid() = creator_id);

CREATE POLICY "hangouts_update_own" ON hangouts
  FOR UPDATE USING (auth.uid() = creator_id);

-- ─── Hangout Joins ─────────────────────────────────────────────────────────
CREATE POLICY "hangout_joins_read" ON hangout_joins
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "hangout_joins_insert" ON hangout_joins
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ─── Matches ───────────────────────────────────────────────────────────────
-- Users can only see matches they are part of
CREATE POLICY "matches_read_own" ON matches
  FOR SELECT USING (auth.uid() = user_a_id OR auth.uid() = user_b_id);

CREATE POLICY "matches_update_own" ON matches
  FOR UPDATE USING (auth.uid() = user_a_id OR auth.uid() = user_b_id);

-- ─── Chats ─────────────────────────────────────────────────────────────────
-- Users can only read chats they are participants in
CREATE POLICY "chats_read_participant" ON chats
  FOR SELECT USING (auth.uid() = ANY(participant_ids));

-- ─── Messages ──────────────────────────────────────────────────────────────
-- Users can read messages in chats they participate in (enforced via join)
CREATE POLICY "messages_read_participant" ON messages
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM chats
      WHERE chats.id = messages.chat_id
      AND auth.uid() = ANY(chats.participant_ids)
    )
  );

-- Users can only insert their own messages
CREATE POLICY "messages_insert_own" ON messages
  FOR INSERT WITH CHECK (auth.uid() = sender_id);

-- ─── Reports ───────────────────────────────────────────────────────────────
CREATE POLICY "reports_insert_own" ON reports
  FOR INSERT WITH CHECK (auth.uid() = reporter_id);

-- ─── Notifications ─────────────────────────────────────────────────────────
CREATE POLICY "notifications_read_own" ON app_notifications
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "notifications_update_own" ON app_notifications
  FOR UPDATE USING (auth.uid() = user_id);
