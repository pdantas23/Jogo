import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/usecases/watch_auth_state.dart';

import '../../fixtures.dart';
import '../../mocks.dart';

void main() {
  late WatchAuthState useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = WatchAuthState(mockRepository);
  });

  group('WatchAuthState', () {
    test('emite UserEntity quando usuário está autenticado', () async {
      when(() => mockRepository.watchAuthState()).thenAnswer(
        (_) => Stream.value(Right<Failure, UserEntity?>(tUserEntity)),
      );

      final stream = useCase();

      await expectLater(
        stream,
        emits(Right<Failure, UserEntity?>(tUserEntity)),
      );
      verify(() => mockRepository.watchAuthState()).called(1);
    });

    test('emite null quando usuário faz logout', () async {
      when(() => mockRepository.watchAuthState()).thenAnswer(
        (_) => Stream.value(const Right<Failure, UserEntity?>(null)),
      );

      final stream = useCase();

      await expectLater(
        stream,
        emits(const Right<Failure, UserEntity?>(null)),
      );
    });

    test('emite múltiplos estados em sequência', () async {
      when(() => mockRepository.watchAuthState()).thenAnswer(
        (_) => Stream.fromIterable([
          Right<Failure, UserEntity?>(tUserEntity),
          const Right<Failure, UserEntity?>(null),
        ]),
      );

      final stream = useCase();

      await expectLater(
        stream,
        emitsInOrder([
          Right<Failure, UserEntity?>(tUserEntity),
          const Right<Failure, UserEntity?>(null),
        ]),
      );
    });
  });
}
