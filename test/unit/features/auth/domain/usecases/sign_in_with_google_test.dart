import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_with_google.dart';

import '../../fixtures.dart';
import '../../mocks.dart';

void main() {
  late SignInWithGoogle useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SignInWithGoogle(mockRepository);
  });

  group('SignInWithGoogle', () {
    test('retorna UserEntity quando repositório retorna Right', () async {
      when(() => mockRepository.signInWithGoogle()).thenAnswer(
        (_) async => Right<Failure, UserEntity>(tRegisteredUserEntity),
      );

      final result = await useCase();

      expect(result, Right<Failure, UserEntity>(tRegisteredUserEntity));
      verify(() => mockRepository.signInWithGoogle()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('propaga SignInFailure quando repositório retorna Left', () async {
      when(() => mockRepository.signInWithGoogle()).thenAnswer(
        (_) async =>
            const Left<Failure, UserEntity>(SignInFailure('Google error')),
      );

      final result = await useCase();

      expect(
        result,
        const Left<Failure, UserEntity>(SignInFailure('Google error')),
      );
    });
  });
}
