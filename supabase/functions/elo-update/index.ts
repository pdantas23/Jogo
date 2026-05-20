// Supabase Edge Function — ELO Update
// Chamada após match ranked finalizado (winner_id preenchido).
// Calcula ELO usando fórmula Elo standard com K-factor dinâmico.

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

/** K-factor baseado na experiência do jogador. */
function getKFactor(totalGames: number): number {
  if (totalGames < 10) return 32;
  if (totalGames < 50) return 24;
  return 16;
}

/** Expected score (probabilidade de vitória). */
function expectedScore(myElo: number, oppElo: number): number {
  return 1 / (1 + Math.pow(10, (oppElo - myElo) / 400));
}

/** Calcula novo ELO. Mínimo: 100. */
function calculateNewElo(
  currentElo: number,
  kFactor: number,
  result: number, // 1 = win, 0 = loss
  expected: number
): number {
  return Math.max(100, Math.round(currentElo + kFactor * (result - expected)));
}

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    const { match_id } = await req.json();

    if (!match_id) {
      return new Response(
        JSON.stringify({ error: "match_id required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // 1. Buscar match
    const { data: match, error: matchErr } = await supabase
      .from("matches")
      .select("*")
      .eq("id", match_id)
      .single();

    if (matchErr || !match) {
      throw new Error(matchErr?.message || "Match not found");
    }

    if (match.mode !== "ranked" || match.status !== "finished" || !match.winner_id) {
      return new Response(
        JSON.stringify({ error: "Match not eligible for ELO update" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // 2. Buscar profiles
    const { data: p1, error: p1Err } = await supabase
      .from("profiles")
      .select("id, elo, wins, losses")
      .eq("id", match.player1_id)
      .single();

    const { data: p2, error: p2Err } = await supabase
      .from("profiles")
      .select("id, elo, wins, losses")
      .eq("id", match.player2_id)
      .single();

    if (p1Err || p2Err || !p1 || !p2) {
      throw new Error("Profile not found");
    }

    // 3. Calcular K-factors
    const k1 = getKFactor(p1.wins + p1.losses);
    const k2 = getKFactor(p2.wins + p2.losses);

    // 4. Calcular expected scores
    const e1 = expectedScore(p1.elo, p2.elo);
    const e2 = expectedScore(p2.elo, p1.elo);

    // 5. Resultado (1 = vitória, 0 = derrota)
    const r1 = match.winner_id === match.player1_id ? 1 : 0;
    const r2 = 1 - r1;

    // 6. Calcular novos ELOs
    const newElo1 = calculateNewElo(p1.elo, k1, r1, e1);
    const newElo2 = calculateNewElo(p2.elo, k2, r2, e2);

    const p1Change = newElo1 - p1.elo;
    const p2Change = newElo2 - p2.elo;

    // 7. Atualizar profiles
    await supabase
      .from("profiles")
      .update({
        elo: newElo1,
        wins: r1 === 1 ? p1.wins + 1 : p1.wins,
        losses: r1 === 0 ? p1.losses + 1 : p1.losses,
      })
      .eq("id", match.player1_id);

    await supabase
      .from("profiles")
      .update({
        elo: newElo2,
        wins: r2 === 1 ? p2.wins + 1 : p2.wins,
        losses: r2 === 0 ? p2.losses + 1 : p2.losses,
      })
      .eq("id", match.player2_id);

    return new Response(
      JSON.stringify({
        player1_elo_change: p1Change,
        player2_elo_change: p2Change,
        player1_new_elo: newElo1,
        player2_new_elo: newElo2,
      }),
      {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: (error as Error).message }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});
