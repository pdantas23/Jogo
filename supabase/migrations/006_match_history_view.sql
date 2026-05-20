-- View para histórico de partidas sem JOIN complexo no client
CREATE OR REPLACE VIEW match_history_view AS
SELECT
  m.id AS match_id,
  m.player1_id,
  m.player2_id,
  m.winner_id,
  m.mode,
  m.finished_at,
  m.board_state,
  p1.username AS p1_username,
  p1.avatar_url AS p1_avatar,
  p2.username AS p2_username,
  p2.avatar_url AS p2_avatar,
  (SELECT COUNT(*)
   FROM moves mv
   WHERE mv.match_id = m.id
  ) AS moves_count
FROM matches m
JOIN profiles p1 ON p1.id = m.player1_id
LEFT JOIN profiles p2 ON p2.id = m.player2_id
WHERE m.status = 'finished';
