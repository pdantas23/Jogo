import 'package:quoridor/features/auth/data/models/user_model.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';

final tCreatedAt = DateTime(2024);

final tUserModel = UserModel(
  id: 'user-123',
  isAnonymous: true,
  elo: 1000,
  wins: 0,
  losses: 0,
  createdAt: tCreatedAt,
);

final tRegisteredUserModel = UserModel(
  id: 'user-456',
  isAnonymous: false,
  elo: 1200,
  wins: 5,
  losses: 3,
  createdAt: tCreatedAt,
  username: 'testuser',
  email: 'test@example.com',
);

final tUserEntity = UserEntity(
  id: 'user-123',
  isAnonymous: true,
  elo: 1000,
  wins: 0,
  losses: 0,
  createdAt: tCreatedAt,
);

final tRegisteredUserEntity = UserEntity(
  id: 'user-456',
  isAnonymous: false,
  elo: 1200,
  wins: 5,
  losses: 3,
  createdAt: tCreatedAt,
  username: 'testuser',
  email: 'test@example.com',
);
