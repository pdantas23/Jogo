// Supabase Edge Function — Matchmaking
// Disparada via HTTP POST ao entrar na fila.
// Lógica:
// 1. Busca jogadores na fila com mesmo modo
// 2. Casual: qualquer par disponível
// 3. Ranked: diferença de ELO ≤ 200 (amplia ±50/min na fila)
// 4. Par encontrado → cria match, remove ambos da fila
// 5. Par não encontrado → retorna { waiting: true }

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    const { player_id, mode, elo } = await req.json();

    if (!player_id || !mode || elo === undefined) {
      return new Response(
        JSON.stringify({ error: "Missing required fields" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Buscar jogadores na fila com mesmo modo (exceto o próprio)
    const { data: queue, error: queueError } = await supabase
      .from("matchmaking_queue")
      .select("*")
      .eq("mode", mode)
      .neq("player_id", player_id)
      .order("joined_at", { ascending: true });

    if (queueError) throw queueError;
    if (!queue || queue.length === 0) {
      return new Response(
        JSON.stringify({ waiting: true }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Encontrar par compatível
    let opponent = null;

    if (mode === "casual") {
      // Casual: primeiro disponível
      opponent = queue[0];
    } else {
      // Ranked: ELO ±200, amplia ±50 por minuto na fila
      const myEntry = await supabase
        .from("matchmaking_queue")
        .select("joined_at")
        .eq("player_id", player_id)
        .single();

      const joinedAt = myEntry.data?.joined_at
        ? new Date(myEntry.data.joined_at)
        : new Date();
      const minutesInQueue = (Date.now() - joinedAt.getTime()) / 60000;
      const eloRange = 200 + Math.floor(minutesInQueue) * 50;

      opponent = queue.find(
        (entry: any) => Math.abs(entry.elo - elo) <= eloRange
      );
    }

    if (!opponent) {
      return new Response(
        JSON.stringify({ waiting: true }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Par encontrado — criar match
    const boardState = {
      p1: { col: 4, row: 0 },
      p2: { col: 4, row: 8 },
      walls: [],
      p1_walls_left: 10,
      p2_walls_left: 10,
      move_count: 0,
    };

    const { data: match, error: matchError } = await supabase
      .from("matches")
      .insert({
        player1_id: player_id,
        player2_id: opponent.player_id,
        status: "active",
        mode: mode,
        board_state: boardState,
        current_turn: player_id,
        started_at: new Date().toISOString(),
      })
      .select()
      .single();

    if (matchError) throw matchError;

    // Remover ambos da fila
    await supabase
      .from("matchmaking_queue")
      .delete()
      .in_("player_id", [player_id, opponent.player_id]);

    return new Response(
      JSON.stringify({ match_id: match.id }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: (error as Error).message }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
