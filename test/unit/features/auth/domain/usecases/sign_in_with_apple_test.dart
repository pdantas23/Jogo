import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_with_apple.dart';

import '../../fixtures.dart';
import '../../mocks.dart';

void main() {
  late SignInWithApple useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SignInWithApple(mockRepository);
  });

  group('SignInWithApple', () {
    test('retorna UserEntity quando repositório retorna Right', () async {
      when(() => mockRepository.signInWithApple()).thenAnswer(
        (_) async => Right<Failure, UserEntity>(tRegisteredUserEntity),
      );

      final result = await useCase();

      expect(result, Right<Failure, UserEntity>(tRegisteredUserEntity));
      verify(() => mockRepository.signInWithApple()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('propaga SignInFailure quando repositório retorna Left', () async {
      when(() => mockRepository.signInWithApple()).thenAnswer(
        (_) async =>
            const Left<Failure, UserEntity>(SignInFailure('Apple error')),
      );

      final result = await useCase();

      expect(
        result,
        const Left<Failure, UserEntity>(SignInFailure('Apple error')),
      );
    });
  });
}
