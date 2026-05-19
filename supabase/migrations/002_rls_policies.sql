-- =============================================================================
-- 002_rls_policies.sql
-- Row Level Security em todas as tabelas.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- profiles
-- -----------------------------------------------------------------------------
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Leitura pública (necessária para ranking e perfis)
CREATE POLICY "profiles_select_public"
  ON profiles FOR SELECT
  USING (true);

-- Escrita apenas do próprio perfil
CREATE POLICY "profiles_update_own"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

-- -----------------------------------------------------------------------------
-- matches — apenas participantes veem e modificam
-- -----------------------------------------------------------------------------
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;

CREATE POLICY "matches_participants"
  ON matches FOR ALL
  USING (auth.uid() IN (player1_id, player2_id));

-- Jogador pode criar match (INSERT) como player1
CREATE POLICY "matches_insert_own"
  ON matches FOR INSERT
  WITH CHECK (auth.uid() = player1_id);

-- -----------------------------------------------------------------------------
-- moves
-- -----------------------------------------------------------------------------
ALTER TABLE moves ENABLE ROW LEVEL SECURITY;

-- Participantes da partida veem os movimentos
CREATE POLICY "moves_select_via_match"
  ON moves FOR SELECT
  USING (
    match_id IN (
      SELECT id FROM matches
      WHERE auth.uid() IN (player1_id, player2_id)
    )
  );

-- Apenas o dono do turno pode inserir movimento
CREATE POLICY "moves_insert_own_turn"
  ON moves FOR INSERT
  WITH CHECK (
    player_id = auth.uid()
    AND match_id IN (
      SELECT id FROM matches
      WHERE current_turn = auth.uid()
    )
  );

-- -----------------------------------------------------------------------------
-- matchmaking_queue — cada jogador vê/gerencia apenas sua entrada
-- -----------------------------------------------------------------------------
ALTER TABLE matchmaking_queue ENABLE ROW LEVEL SECURITY;

CREATE POLICY "queue_own"
  ON matchmaking_queue FOR ALL
  USING (auth.uid() = player_id);

-- -----------------------------------------------------------------------------
-- analytics_events — usuário insere apenas os próprios eventos
-- -----------------------------------------------------------------------------
ALTER TABLE analytics_events ENABLE ROW LEVEL SECURITY;

CREATE POLICY "analytics_insert_own"
  ON analytics_events FOR INSERT
  WITH CHECK (auth.uid() = user_id OR user_id IS NULL);

-- -----------------------------------------------------------------------------
-- feature_flags — leitura pública, escrita restrita ao service_role
-- -----------------------------------------------------------------------------
ALTER TABLE feature_flags ENABLE ROW LEVEL SECURITY;

CREATE POLICY "flags_select_all"
  ON feature_flags FOR SELECT
  USING (true);
-- Escrita bloqueada para anon/authenticated — apenas service_role via Edge Function
