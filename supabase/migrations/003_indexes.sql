-- =============================================================================
-- 003_indexes.sql
-- Índices para queries críticas de performance.
-- =============================================================================

-- moves — busca por partida (mais frequente: reconstruir estado)
CREATE INDEX idx_moves_match_id
  ON moves(match_id);

-- moves — ordenação determinística por número de jogada
CREATE INDEX idx_moves_match_number
  ON moves(match_id, move_number);

-- matches — filtro por status (matchmaking busca 'waiting')
CREATE INDEX idx_matches_status
  ON matches(status);

-- matchmaking_queue — busca por ELO próximo (ranked)
CREATE INDEX idx_queue_elo
  ON matchmaking_queue(elo);

-- profiles — leaderboard ordenado por ELO decrescente
CREATE INDEX idx_profiles_elo
  ON profiles(elo DESC);

-- analytics — queries por usuário + data
CREATE INDEX idx_analytics_user_date
  ON analytics_events(user_id, created_at);
