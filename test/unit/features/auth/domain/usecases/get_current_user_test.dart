import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/usecases/get_current_user.dart';

import '../../fixtures.dart';
import '../../mocks.dart';

void main() {
  late GetCurrentUser useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = GetCurrentUser(mockRepository);
  });

  group('GetCurrentUser', () {
    test('retorna UserEntity quando há sessão ativa', () async {
      when(() => mockRepository.getCurrentUser()).thenAnswer(
        (_) async => Right<Failure, UserEntity?>(tUserEntity),
      );

      final result = await useCase();

      expect(result, Right<Failure, UserEntity?>(tUserEntity));
      verify(() => mockRepository.getCurrentUser()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('retorna null quando não há sessão ativa', () async {
      when(() => mockRepository.getCurrentUser()).thenAnswer(
        (_) async => const Right<Failure, UserEntity?>(null),
      );

      final result = await useCase();

      expect(result, const Right<Failure, UserEntity?>(null));
    });

    test('propaga NetworkFailure quando sem conexão', () async {
      when(() => mockRepository.getCurrentUser()).thenAnswer(
        (_) async => const Left<Failure, UserEntity?>(NetworkFailure()),
      );

      final result = await useCase();

      expect(result, const Left<Failure, UserEntity?>(NetworkFailure()));
    });
  });
}
