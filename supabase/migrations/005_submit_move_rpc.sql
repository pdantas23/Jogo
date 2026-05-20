-- Transação atômica: INSERT move + UPDATE match
-- Evita race condition entre INSERT em moves e UPDATE em matches
-- Chamada via supabase.rpc('submit_move', params: {...})
CREATE OR REPLACE FUNCTION submit_move(
  p_match_id UUID,
  p_player_id UUID,
  p_move_number INTEGER,
  p_move_type TEXT,
  p_payload JSONB,
  p_new_board_state JSONB,
  p_next_turn_player_id UUID,
  p_winner_id UUID DEFAULT NULL
) RETURNS void AS $$
BEGIN
  INSERT INTO moves (match_id, player_id, move_number, move_type, payload)
  VALUES (p_match_id, p_player_id, p_move_number, p_move_type, p_payload);

  UPDATE matches SET
    board_state = p_new_board_state,
    current_turn = p_next_turn_player_id,
    status = CASE WHEN p_winner_id IS NOT NULL THEN 'finished' ELSE status END,
    winner_id = COALESCE(p_winner_id, winner_id),
    finished_at = CASE WHEN p_winner_id IS NOT NULL THEN now() ELSE finished_at END
  WHERE id = p_match_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
