-- Enable RLS
ALTER TABLE player_stats ENABLE ROW LEVEL SECURITY;

-- Drop existing policies
DROP POLICY IF EXISTS "Users can view their own stats" ON player_stats;
DROP POLICY IF EXISTS "Users can update their own stats" ON player_stats;
DROP POLICY IF EXISTS "Anyone can view leaderboard" ON player_stats;

-- Create policies
CREATE POLICY "Users can view their own stats"
  ON player_stats
  FOR SELECT
  USING (auth.uid()::text = player_id OR auth.role() = 'service_role');

CREATE POLICY "Users can update their own stats"
  ON player_stats
  FOR UPDATE
  USING (auth.uid()::text = player_id OR auth.role() = 'service_role')
  WITH CHECK (auth.uid()::text = player_id OR auth.role() = 'service_role');

CREATE POLICY "Anyone can view leaderboard"
  ON player_stats
  FOR SELECT
  USING (true);

CREATE POLICY "Service role can insert stats"
  ON player_stats
  FOR INSERT
  WITH CHECK (auth.role() = 'service_role');

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_player_stats_total_score ON player_stats(total_score DESC);
CREATE INDEX IF NOT EXISTS idx_player_stats_games_played ON player_stats(games_played DESC);