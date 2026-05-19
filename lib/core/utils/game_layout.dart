import 'package:flutter/widgets.dart';
import 'package:quoridor/core/constants/game_constants.dart';

/// Utilitário para calcular dimensões do tabuleiro de forma responsiva.
///
/// Usa 90% do lado menor da tela para garantir que o tabuleiro
/// caiba em qualquer dispositivo sem scroll.
abstract final class GameLayout {
  /// Calcula o tamanho de célula adaptado à tela atual.
  ///
  /// Divide 90% do menor lado da tela pelo espaço total necessário
  /// (9 células + 8 gaps proporcionais).
  static double cellSize(BuildContext context) {
    final shortest = MediaQuery.of(context).size.shortestSide;
    const gapRatio = GameConstants.gapSize / GameConstants.cellSizeBase;
    const totalUnits =
        GameConstants.boardSize + gapRatio * (GameConstants.boardSize - 1);
    return (shortest * 0.9) / totalUnits;
  }

  /// Calcula o tamanho total do tabuleiro em pixels para a tela atual.
  static double boardSize(BuildContext context) {
    final cell = cellSize(context);
    return cell * GameConstants.boardSize +
        GameConstants.gapSize * (GameConstants.boardSize - 1);
  }
}
