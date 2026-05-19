import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';

import '../fixtures.dart';
import '../mocks.dart';

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource mockRemote;
  late MockNetworkInfo mockNetwork;

  setUp(() {
    mockRemote = MockAuthRemoteDataSource();
    mockNetwork = MockNetworkInfo();
    repository = AuthRepositoryImpl(
      remote: mockRemote,
      network: mockNetwork,
    );
  });

  void arrangeConnected() {
    when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
  }

  void arrangeDisconnected() {
    when(() => mockNetwork.isConnected).thenAnswer((_) async => false);
  }

  group('signInAnonymous', () {
    test('retorna UserEntity quando conectado e datasource retorna model',
        () async {
      arrangeConnected();
      when(() => mockRemote.signInAnonymous())
          .thenAnswer((_) async => tUserModel);

      final result = await repository.signInAnonymous();

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('esperava Right'),
        (r) {
          expect(r.id, tUserModel.id);
          expect(r.isAnonymous, tUserModel.isAnonymous);
        },
      );
    });

    test('retorna NetworkFailure quando sem conexão', () async {
      arrangeDisconnected();

      final result = await repository.signInAnonymous();

      expect(result, const Left<Failure, UserEntity>(NetworkFailure()));
      verifyNever(() => mockRemote.signInAnonymous());
    });

    test('retorna SignInFailure quando datasource lança SupabaseException',
        () async {
      arrangeConnected();
      when(() => mockRemote.signInAnonymous())
          .thenThrow(const SupabaseException('auth error'));

      final result = await repository.signInAnonymous();

      expect(result.isLeft(), true);
      result.fold(
        (l) {
          expect(l, isA<SignInFailure>());
          expect(l.message, 'auth error');
        },
        (r) => fail('esperava Left'),
      );
    });

    test('retorna AccountLinkFailure quando email já registrado', () async {
      arrangeConnected();
      when(() => mockRemote.signInAnonymous())
          .thenThrow(const SupabaseException('already registered'));

      final result = await repository.signInAnonymous();

      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<AccountLinkFailure>()),
        (r) => fail('esperava Left'),
      );
    });

    test('retorna UnauthorizedFailure quando mensagem contém JWT', () async {
      arrangeConnected();
      when(() => mockRemote.signInAnonymous())
          .thenThrow(const SupabaseException('JWT expired'));

      final result = await repository.signInAnonymous();

      expect(
        result,
        const Left<Failure, UserEntity>(UnauthorizedFailure()),
      );
    });

    test('retorna ServerFailure para exceção genérica', () async {
      arrangeConnected();
      when(() => mockRemote.signInAnonymous())
          .thenThrow(Exception('unexpected'));

      final result = await repository.signInAnonymous();

      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<ServerFailure>()),
        (r) => fail('esperava Left'),
      );
    });
  });

  group('signInWithGoogle', () {
    test('retorna UserEntity quando datasource retorna model', () async {
      arrangeConnected();
      when(() => mockRemote.signInWithGoogle())
          .thenAnswer((_) async => tRegisteredUserModel);

      final result = await repository.signInWithGoogle();

      expect(result.isRight(), true);
    });

    test('retorna NetworkFailure quando sem conexão', () async {
      arrangeDisconnected();

      final result = await repository.signInWithGoogle();

      expect(result, const Left<Failure, UserEntity>(NetworkFailure()));
    });
  });

  group('signInWithApple', () {
    test('retorna UserEntity quando datasource retorna model', () async {
      arrangeConnected();
      when(() => mockRemote.signInWithApple())
          .thenAnswer((_) async => tRegisteredUserModel);

      final result = await repository.signInWithApple();

      expect(result.isRight(), true);
    });

    test('retorna NetworkFailure quando sem conexão', () async {
      arrangeDisconnected();

      final result = await repository.signInWithApple();

      expect(result, const Left<Failure, UserEntity>(NetworkFailure()));
    });
  });

  group('upgradeWithEmail', () {
    test('retorna UserEntity registrado quando datasource retorna model',
        () async {
      arrangeConnected();
      when(
        () => mockRemote.upgradeWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
          username: any(named: 'username'),
        ),
      ).thenAnswer((_) async => tRegisteredUserModel);

      final result = await repository.upgradeWithEmail(
        email: 'test@example.com',
        password: 'password123',
        username: 'testuser',
      );

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('esperava Right'),
        (r) => expect(r.isAnonymous, false),
      );
    });

    test('retorna AccountLinkFailure quando email já em uso', () async {
      arrangeConnected();
      when(
        () => mockRemote.upgradeWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
          username: any(named: 'username'),
        ),
      ).thenThrow(const SupabaseException('already in use'));

      final result = await repository.upgradeWithEmail(
        email: 'test@example.com',
        password: 'password123',
        username: 'testuser',
      );

      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<AccountLinkFailure>()),
        (r) => fail('esperava Left'),
      );
    });
  });

  group('signOut', () {
    test('retorna Unit quando sign out é bem-sucedido', () async {
      arrangeConnected();
      when(() => mockRemote.signOut()).thenAnswer((_) async {});

      final result = await repository.signOut();

      expect(result, const Right<Failure, Unit>(unit));
    });

    test('retorna NetworkFailure quando sem conexão', () async {
      arrangeDisconnected();

      final result = await repository.signOut();

      expect(result, const Left<Failure, Unit>(NetworkFailure()));
    });
  });

  group('getCurrentUser', () {
    test('retorna UserEntity quando datasource retorna model', () async {
      arrangeConnected();
      when(() => mockRemote.getCurrentUser())
          .thenAnswer((_) async => tUserModel);

      final result = await repository.getCurrentUser();

      expect(result.isRight(), true);
    });

    test('retorna null quando datasource retorna null', () async {
      arrangeConnected();
      when(() => mockRemote.getCurrentUser()).thenAnswer((_) async => null);

      final result = await repository.getCurrentUser();

      expect(result, const Right<Failure, UserEntity?>(null));
    });

    test('retorna NetworkFailure quando sem conexão', () async {
      arrangeDisconnected();

      final result = await repository.getCurrentUser();

      expect(result, const Left<Failure, UserEntity?>(NetworkFailure()));
    });
  });

  group('watchAuthState', () {
    test('emite Right(UserEntity) quando datasource emite model', () async {
      when(() => mockRemote.watchAuthState())
          .thenAnswer((_) => Stream.value(tUserModel));

      final stream = repository.watchAuthState();

      await expectLater(
        stream,
        emits(
          predicate<Either<Failure, dynamic>>(
            (e) => e.isRight(),
            'é Right',
          ),
        ),
      );
    });

    test('emite Right(null) quando datasource emite null', () async {
      when(() => mockRemote.watchAuthState())
          .thenAnswer((_) => Stream.value(null));

      final stream = repository.watchAuthState();

      await expectLater(
        stream,
        emits(const Right<Failure, UserEntity?>(null)),
      );
    });
  });
}
