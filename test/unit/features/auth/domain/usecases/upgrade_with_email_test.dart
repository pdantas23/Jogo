import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/usecases/upgrade_with_email.dart';

import '../../fixtures.dart';
import '../../mocks.dart';

void main() {
  late UpgradeWithEmail useCase;
  late MockAuthRepository mockRepository;

  const tParams = UpgradeWithEmailParams(
    email: 'test@example.com',
    password: 'password123',
    username: 'testuser',
  );

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = UpgradeWithEmail(mockRepository);
  });

  group('UpgradeWithEmail', () {
    test('retorna UserEntity registrado quando repositório retorna Right',
        () async {
      when(
        () => mockRepository.upgradeWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
          username: any(named: 'username'),
        ),
      ).thenAnswer(
        (_) async => Right<Failure, UserEntity>(tRegisteredUserEntity),
      );

      final result = await useCase(tParams);

      expect(result, Right<Failure, UserEntity>(tRegisteredUserEntity));
      verify(
        () => mockRepository.upgradeWithEmail(
          email: tParams.email,
          password: tParams.password,
          username: tParams.username,
        ),
      ).called(1);
    });

    test('propaga AccountLinkFailure quando email já está em uso', () async {
      when(
        () => mockRepository.upgradeWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
          username: any(named: 'username'),
        ),
      ).thenAnswer(
        (_) async => const Left<Failure, UserEntity>(
          AccountLinkFailure('Email already in use'),
        ),
      );

      final result = await useCase(tParams);

      expect(
        result,
        const Left<Failure, UserEntity>(
          AccountLinkFailure('Email already in use'),
        ),
      );
    });

    test('passa parâmetros corretamente ao repositório', () async {
      when(
        () => mockRepository.upgradeWithEmail(
          email: tParams.email,
          password: tParams.password,
          username: tParams.username,
        ),
      ).thenAnswer(
        (_) async => Right<Failure, UserEntity>(tRegisteredUserEntity),
      );

      await useCase(tParams);

      verify(
        () => mockRepository.upgradeWithEmail(
          email: 'test@example.com',
          password: 'password123',
          username: 'testuser',
        ),
      ).called(1);
    });
  });
}
