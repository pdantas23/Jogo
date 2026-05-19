-- =============================================================================
-- 004_realtime_config.sql
-- Habilita Supabase Realtime nas tabelas que precisam de sincronização.
-- =============================================================================

-- moves: oponente recebe cada novo movimento em tempo real
ALTER PUBLICATION supabase_realtime ADD TABLE moves;

-- matches: mudanças de status, turno e timer propagadas para ambos os clientes
ALTER PUBLICATION supabase_realtime ADD TABLE matches;

-- matchmaking_queue: notifica quando par é encontrado
ALTER PUBLICATION supabase_realtime ADD TABLE matchmaking_queue;
