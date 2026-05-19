import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_out.dart';

import '../../mocks.dart';

void main() {
  late SignOut useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SignOut(mockRepository);
  });

  group('SignOut', () {
    test('retorna Unit quando sign out é bem-sucedido', () async {
      when(() => mockRepository.signOut()).thenAnswer(
        (_) async => const Right<Failure, Unit>(unit),
      );

      final result = await useCase();

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => mockRepository.signOut()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('propaga ServerFailure quando repositório retorna Left', () async {
      when(() => mockRepository.signOut()).thenAnswer(
        (_) async =>
            const Left<Failure, Unit>(ServerFailure('sign out error')),
      );

      final result = await useCase();

      expect(
        result,
        const Left<Failure, Unit>(ServerFailure('sign out error')),
      );
    });
  });
}
