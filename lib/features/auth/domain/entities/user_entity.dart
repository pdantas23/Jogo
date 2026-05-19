import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_entity.freezed.dart';

/// Entidade de usuário do domínio.
///
/// Invariantes:
///   - [canPlayRanked] é o único guard de acesso ao modo ranked
///   - Anônimos sempre podem jogar casual e offline
///   - O app NUNCA força login — o anônimo é criado automaticamente
@freezed
abstract class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String id,
    required bool isAnonymous,
    required int elo,
    required int wins,
    required int losses,
    required DateTime createdAt,
    String? username,
    String? email,
    String? avatarUrl,
  }) = _UserEntity;

  const UserEntity._();

  /// Somente usuários registrados (não-anônimos) podem jogar ranked.
  bool get canPlayRanked => !isAnonymous;

  /// Qualquer usuário pode jogar casual (anônimo ou registrado).
  bool get canPlayCasual => true;

  /// Qualquer usuário pode jogar offline — sem necessidade de conta.
  bool get canPlayOffline => true;
}
