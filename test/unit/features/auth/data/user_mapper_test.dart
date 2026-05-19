import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/auth/data/mappers/user_mapper.dart';

import '../fixtures.dart';

void main() {
  group('UserMapper', () {
    group('toEntity', () {
      test('mapeia UserModel anônimo para UserEntity corretamente', () {
        final entity = UserMapper.toEntity(tUserModel);

        expect(entity.id, tUserModel.id);
        expect(entity.isAnonymous, tUserModel.isAnonymous);
        expect(entity.elo, tUserModel.elo);
        expect(entity.wins, tUserModel.wins);
        expect(entity.losses, tUserModel.losses);
        expect(entity.createdAt, tUserModel.createdAt);
        expect(entity.username, isNull);
        expect(entity.email, isNull);
        expect(entity.avatarUrl, isNull);
      });

      test('mapeia UserModel registrado com campos opcionais', () {
        final entity = UserMapper.toEntity(tRegisteredUserModel);

        expect(entity.id, tRegisteredUserModel.id);
        expect(entity.isAnonymous, false);
        expect(entity.username, 'testuser');
        expect(entity.email, 'test@example.com');
      });

      test('canPlayRanked é false para usuário anônimo', () {
        final entity = UserMapper.toEntity(tUserModel);
        expect(entity.canPlayRanked, false);
      });

      test('canPlayRanked é true para usuário registrado', () {
        final entity = UserMapper.toEntity(tRegisteredUserModel);
        expect(entity.canPlayRanked, true);
      });
    });

    group('fromEntity', () {
      test('mapeia UserEntity para UserModel corretamente', () {
        final model = UserMapper.fromEntity(tUserEntity);

        expect(model.id, tUserEntity.id);
        expect(model.isAnonymous, tUserEntity.isAnonymous);
        expect(model.elo, tUserEntity.elo);
        expect(model.wins, tUserEntity.wins);
        expect(model.losses, tUserEntity.losses);
        expect(model.createdAt, tUserEntity.createdAt);
      });

      test('toEntity(fromEntity(entity)) preserva todos os campos', () {
        final model = UserMapper.fromEntity(tRegisteredUserEntity);
        final entity = UserMapper.toEntity(model);

        expect(entity.id, tRegisteredUserEntity.id);
        expect(entity.isAnonymous, tRegisteredUserEntity.isAnonymous);
        expect(entity.username, tRegisteredUserEntity.username);
        expect(entity.email, tRegisteredUserEntity.email);
        expect(entity.elo, tRegisteredUserEntity.elo);
      });
    });
  });
}
