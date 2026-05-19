-- =============================================================================
-- 001_initial_schema.sql
-- Criação das tabelas principais do Quoridor Mobile.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- profiles — espelha auth.users com dados de jogo
-- -----------------------------------------------------------------------------
CREATE TABLE profiles (
  id            UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username      TEXT UNIQUE,                 -- NULL para anônimos
  email         TEXT UNIQUE,                 -- NULL para anônimos
  avatar_url    TEXT,
  elo           INTEGER NOT NULL DEFAULT 1000,
  wins          INTEGER NOT NULL DEFAULT 0,
  losses        INTEGER NOT NULL DEFAULT 0,
  draws         INTEGER NOT NULL DEFAULT 0,
  is_anonymous  BOOLEAN NOT NULL DEFAULT true,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Atualiza updated_at automaticamente
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- -----------------------------------------------------------------------------
-- Trigger: cria profile automaticamente ao criar usuário no Supabase Auth
--
-- NOTA: usa auth.users.is_anonymous (coluna nativa do Supabase SDK atual).
-- Não confia em raw_user_meta_data->>'provider' pois o valor varia por versão.
-- Verificar com: SELECT is_anonymous, raw_user_meta_data FROM auth.users LIMIT 5;
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, is_anonymous)
  VALUES (NEW.id, COALESCE(NEW.is_anonymous, false));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- -----------------------------------------------------------------------------
-- matches
-- -----------------------------------------------------------------------------
CREATE TABLE matches (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  player1_id        UUID NOT NULL REFERENCES profiles(id),
  player2_id        UUID REFERENCES profiles(id),      -- NULL enquanto aguarda par
  status            TEXT NOT NULL DEFAULT 'waiting'
                    CHECK (status IN ('waiting','active','finished','abandoned')),
  mode              TEXT NOT NULL DEFAULT 'casual'
                    CHECK (mode IN ('offline','casual','ranked')),
  room_code         TEXT UNIQUE,                        -- salas privadas
  winner_id         UUID REFERENCES profiles(id),
  board_state       JSONB NOT NULL DEFAULT '{}',        -- snapshot completo do tabuleiro
  current_turn      UUID REFERENCES profiles(id),
  time_control_s    INTEGER NOT NULL DEFAULT 300,
  p1_time_left_ms   INTEGER NOT NULL DEFAULT 300000,
  p2_time_left_ms   INTEGER NOT NULL DEFAULT 300000,
  bot_difficulty    TEXT CHECK (bot_difficulty IN ('easy','medium','hard')),
  started_at        TIMESTAMPTZ,
  finished_at       TIMESTAMPTZ,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- -----------------------------------------------------------------------------
-- moves — log auditável de todos os movimentos
-- payload pawn:  { "to": { "col": 4, "row": 3 } }
-- payload wall:  { "pos": { "col": 4, "row": 3 }, "orientation": "h" }
-- -----------------------------------------------------------------------------
CREATE TABLE moves (
  id            BIGSERIAL PRIMARY KEY,
  match_id      UUID NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  player_id     UUID NOT NULL REFERENCES profiles(id),
  move_number   INTEGER NOT NULL,
  move_type     TEXT NOT NULL CHECK (move_type IN ('pawn','wall')),
  payload       JSONB NOT NULL,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(match_id, move_number)  -- garante ordenação determinística
);

-- -----------------------------------------------------------------------------
-- matchmaking_queue
-- -----------------------------------------------------------------------------
CREATE TABLE matchmaking_queue (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  player_id   UUID NOT NULL UNIQUE REFERENCES profiles(id),
  elo         INTEGER NOT NULL,
  mode        TEXT NOT NULL CHECK (mode IN ('casual','ranked')),
  joined_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- -----------------------------------------------------------------------------
-- analytics_events
-- -----------------------------------------------------------------------------
CREATE TABLE analytics_events (
  id            BIGSERIAL PRIMARY KEY,
  user_id       UUID REFERENCES profiles(id),
  event_name    TEXT NOT NULL,
  properties    JSONB DEFAULT '{}',
  session_id    TEXT,
  platform      TEXT,
  app_version   TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- -----------------------------------------------------------------------------
-- feature_flags
-- -----------------------------------------------------------------------------
CREATE TABLE feature_flags (
  key           TEXT PRIMARY KEY,
  enabled       BOOLEAN NOT NULL DEFAULT false,
  rollout_pct   INTEGER NOT NULL DEFAULT 0
                CHECK (rollout_pct BETWEEN 0 AND 100),
  description   TEXT,
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed das flags da v1
INSERT INTO feature_flags (key, enabled, rollout_pct, description) VALUES
  ('ranked_matchmaking', true,  100, 'Matchmaking ranqueado'),
  ('casual_matchmaking', true,  100, 'Matchmaking casual'),
  ('offline_bot',        true,  100, 'Modo offline vs bot'),
  ('tournament_mode',    false, 0,   'Modo torneio (futuro)'),
  ('skins_store',        false, 0,   'Loja de skins (futuro)'),
  ('spectator_mode',     false, 0,   'Modo espectador (futuro)');
