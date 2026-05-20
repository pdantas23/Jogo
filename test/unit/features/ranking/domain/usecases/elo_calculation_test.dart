import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Cálculo de ELO puro — mesma lógica da Edge Function.
/// Testado em Dart para validar antes de deployar.
int getKFactor(int totalGames) {
  if (totalGames < 10) return 32;
  if (totalGames < 50) return 24;
  return 16;
}

double expectedScore(int myElo, int oppElo) {
  return 1 / (1 + pow(10, (oppElo - myElo) / 400));
}

int calculateNewElo(int currentElo, int kFactor, int result, double expected) {
  return max(100, (currentElo + kFactor * (result - expected)).round());
}

void main() {
  group('ELO Calculation', () {
    group('K-factor', () {
      test('deve retornar 32 para < 10 jogos', () {
        expect(getKFactor(0), 32);
        expect(getKFactor(5), 32);
        expect(getKFactor(9), 32);
      });

      test('deve retornar 24 para 10-49 jogos', () {
        expect(getKFactor(10), 24);
        expect(getKFactor(30), 24);
        expect(getKFactor(49), 24);
      });

      test('deve retornar 16 para >= 50 jogos', () {
        expect(getKFactor(50), 16);
        expect(getKFactor(100), 16);
      });
    });

    group('expectedScore', () {
      test('deve retornar ~0.5 para ELOs iguais', () {
        expect(expectedScore(1200, 1200), closeTo(0.5, 0.001));
      });

      test('deve retornar > 0.5 quando jogador tem ELO maior', () {
        expect(expectedScore(1400, 1200), greaterThan(0.5));
      });

      test('deve retornar < 0.5 quando jogador tem ELO menor', () {
        expect(expectedScore(1000, 1200), lessThan(0.5));
      });

      test('200 pontos de diferença ≈ 0.76 vs 0.24', () {
        final e = expectedScore(1200, 1000);
        expect(e, closeTo(0.76, 0.01));
      });
    });

    group('calculateNewElo', () {
      test('vitória contra ELO igual — K=32 → +16', () {
        final expected = expectedScore(1200, 1200);
        final newElo = calculateNewElo(1200, 32, 1, expected);
        expect(newElo, 1216);
      });

      test('derrota contra ELO igual — K=32 → -16', () {
        final expected = expectedScore(1200, 1200);
        final newElo = calculateNewElo(1200, 32, 0, expected);
        expect(newElo, 1184);
      });

      test('vitória contra ELO muito superior — ganho maior', () {
        final expected = expectedScore(1000, 1400);
        final newElo = calculateNewElo(1000, 32, 1, expected);
        // Expected ≈ 0.09 → gain ≈ 32 * 0.91 ≈ 29
        expect(newElo, greaterThan(1025));
      });

      test('derrota contra ELO muito inferior — perda maior', () {
        final expected = expectedScore(1400, 1000);
        final newElo = calculateNewElo(1400, 32, 0, expected);
        // Expected ≈ 0.91 → loss ≈ 32 * 0.91 ≈ 29
        expect(newElo, lessThan(1375));
      });

      test('ELO mínimo de 100', () {
        final newElo = calculateNewElo(100, 32, 0, 0.5);
        expect(newElo, greaterThanOrEqualTo(100));
      });

      test('soma dos ELO changes é ≈ 0 (zero-sum)', () {
        const elo1 = 1200;
        const elo2 = 1100;
        final e1 = expectedScore(elo1, elo2);
        final e2 = expectedScore(elo2, elo1);

        // P1 wins
        final new1 = calculateNewElo(elo1, 16, 1, e1);
        final new2 = calculateNewElo(elo2, 16, 0, e2);

        final change1 = new1 - elo1;
        final change2 = new2 - elo2;

        // Rounding may cause ±1 difference
        expect((change1 + change2).abs(), lessThanOrEqualTo(1));
      });

      test('K=16 produz menor variação que K=32', () {
        final expected = expectedScore(1200, 1200);
        final eloK32 = calculateNewElo(1200, 32, 1, expected);
        final eloK16 = calculateNewElo(1200, 16, 1, expected);

        expect(eloK32 - 1200, greaterThan(eloK16 - 1200));
      });
    });
  });
}
