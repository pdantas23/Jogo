import 'package:dartz/dartz.dart';

/// Extensões de conveniência sobre [Either].
extension EitherExtensions<L, R> on Either<L, R> {
  /// Retorna o valor direito ou `null` se for Left.
  R? get rightOrNull => fold((_) => null, (r) => r);

  /// Retorna o valor esquerdo ou `null` se for Right.
  L? get leftOrNull => fold((l) => l, (_) => null);

  /// Verdadeiro se for Right.
  bool get isRight => fold((_) => false, (_) => true);

  /// Verdadeiro se for Left.
  bool get isLeft => fold((_) => true, (_) => false);
}
