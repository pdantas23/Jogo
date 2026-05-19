import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_anonymous.dart';

import '../../fixtures.dart';
import '../../mocks.dart';

void main() {
  late SignInAnonymous useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SignInAnonymous(mockRepository);
  });

  group('SignInAnonymous', () {
    test('retorna UserEntity quando repositório retorna Right', () async {
      when(() => mockRepository.signInAnonymous())
          .thenAnswer((_) async => Right<Failure, UserEntity>(tUserEntity));

      final result = await useCase();

      expect(result, Right<Failure, UserEntity>(tUserEntity));
      verify(() => mockRepository.signInAnonymous()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('propaga NetworkFailure quando repositório retorna Left', () async {
      when(() => mockRepository.signInAnonymous()).thenAnswer(
        (_) async => const Left<Failure, UserEntity>(NetworkFailure()),
      );

      final result = await useCase();

      expect(result, const Left<Failure, UserEntity>(NetworkFailure()));
    });
  });
}
