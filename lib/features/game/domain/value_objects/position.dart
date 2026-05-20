import 'dart:math' as math;

import 'package:dartz/dartz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/core/errors/failures.dart';

part 'position.freezed.dart';

/// Posição (coluna, linha) no tabuleiro 9×9.
///
/// Invariantes:
///   - [col] e [row] devem estar entre 0 e 8 (inclusive)
///   - Use [create] para validação segura via [Either]
@freezed
abstract class Position with _$Position {
  const factory Position({
    required int col,
    required int row,
  }) = _Position;

  const Position._();

  /// Cria uma [Position] validada.
  ///
  /// Retorna [InvalidPositionFailure] se [col] ou [row] estiver fora de 0–8.
  static Either<Failure, Position> create(int col, int row) {
    if (col < 0 || col > 8 || row < 0 || row > 8) {
      return const Left(InvalidPositionFailure());
    }
    return Right(Position(col: col, row: row));
  }

  /// Verifica se a posição está dentro do tabuleiro.
  bool get isValid => col >= 0 && col <= 8 && row >= 0 && row <= 8;

  /// Distância euclidiana até outra posição.
  double distanceTo(Position other) {
    final dx = (col - other.col).toDouble();
    final dy = (row - other.row).toDouble();
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Distância Manhattan até outra posição.
  int manhattanTo(Position other) {
    return (col - other.col).abs() + (row - other.row).abs();
  }
}
