import 'package:quoridor/features/auth/data/models/user_model.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';

/// Converte entre [UserModel] (data) e [UserEntity] (domain).
abstract final class UserMapper {
  /// Converte [UserModel] → [UserEntity].
  static UserEntity toEntity(UserModel model) => UserEntity(
        id: model.id,
        isAnonymous: model.isAnonymous,
        username: model.username,
        email: model.email,
        avatarUrl: model.avatarUrl,
        elo: model.elo,
        wins: model.wins,
        losses: model.losses,
        createdAt: model.createdAt,
      );

  /// Converte [UserEntity] → [UserModel].
  static UserModel fromEntity(UserEntity entity) => UserModel(
        id: entity.id,
        isAnonymous: entity.isAnonymous,
        username: entity.username,
        email: entity.email,
        avatarUrl: entity.avatarUrl,
        elo: entity.elo,
        wins: entity.wins,
        losses: entity.losses,
        createdAt: entity.createdAt,
      );
}
