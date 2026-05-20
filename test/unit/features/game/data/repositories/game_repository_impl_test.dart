import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/data/mappers/game_mapper.dart';
import 'package:quoridor/features/game/data/models/game_state_model.dart';
import 'package:quoridor/features/game/data/models/move_model.dart';
import 'package:quoridor/features/game/data/repositories/game_repository_impl.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';

import '../fixtures.dart';
import '../mocks.dart';

void main() {
  late GameRepositoryImpl sut;
  late MockGameRemoteDataSource mockRemote;
  late MockGameLocalDataSource mockLocal;
  late MockNetworkInfo mockNetwork;

  setUp(() {
    mockRemote = MockGameRemoteDataSource();
    mockLocal = MockGameLocalDataSource();
    mockNetwork = MockNetworkInfo();
    sut = GameRepositoryImpl(
      remote: mockRemote,
      local: mockLocal,
      network: mockNetwork,
    );
  });

  setUpAll(() {
    registerFallbackValue(tGameStateModel);
    registerFallbackValue(
      GameMapper.toEntity(tGameStateModel),
    );
    registerFallbackValue(tPawnMoveModel);
  });

  void arrangeConnected() {
    when(() => mockNetwork.isConnected)
        .thenAnswer((_) async => true);
  }

  void arrangeDisconnected() {
    when(() => mockNetwork.isConnected)
        .thenAnswer((_) async => false);
  }

  group('createMatch', () {
    test('deve criar partida remota quando online e modo casual', () async {
      arrangeConnected();
      when(
        () => mockRemote.createMatch(
          mode: any(named: 'mode'),
          player1Id: any(named: 'player1Id'),
          player2Id: any(named: 'player2Id'),
          botDifficulty: any(named: 'botDifficulty'),
          timeControlS: any(named: 'timeControlS'),
        ),
      ).thenAnswer((_) async => tGameStateModel);
      when(() => mockLocal.cacheActiveGame(any()))
          .thenAnswer((_) async {});

      final entity = GameMapper.toEntity(tGameStateModel);
      final result = await sut.createMatch(entity);

      expect(result, isA<Right<Failure, GameStateEntity>>());
      verify(() => mockRemote.createMatch(
            mode: 'casual',
            player1Id: 'player-1',
            player2Id: 'player-2',
            botDifficulty: null,
            timeControlS: any(named: 'timeControlS'),
          )).called(1);
      verify(() => mockLocal.cacheActiveGame(any())).called(1);
    });

    test('deve salvar apenas localmente quando modo offline', () async {
      when(() => mockLocal.cacheActiveGame(any()))
          .thenAnswer((_) async {});

      final entity = GameMapper.toEntity(tOfflineGameStateModel);
      final result = await sut.createMatch(entity);

      expect(result, isA<Right<Failure, GameStateEntity>>());
      verifyNever(
        () => mockRemote.createMatch(
          mode: any(named: 'mode'),
          player1Id: any(named: 'player1Id'),
        ),
      );
    });

    test('deve retornar NetworkFailure quando offline', () async {
      arrangeDisconnected();
      final entity = GameMapper.toEntity(tGameStateModel);
      final result = await sut.createMatch(entity);

      result.fold(
        (f) => expect(f, isA<NetworkFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve retornar ServerFailure em SupabaseException', () async {
      arrangeConnected();
      when(
        () => mockRemote.createMatch(
          mode: any(named: 'mode'),
          player1Id: any(named: 'player1Id'),
          player2Id: any(named: 'player2Id'),
          botDifficulty: any(named: 'botDifficulty'),
          timeControlS: any(named: 'timeControlS'),
        ),
      ).thenThrow(const SupabaseException('DB error'));

      final entity = GameMapper.toEntity(tGameStateModel);
      final result = await sut.createMatch(entity);

      result.fold(
        (f) => expect(f, isA<ServerFailure>()),
        (_) => fail('Esperava Left'),
      );
    });
  });

  group('getMatch', () {
    test('deve retornar do cache se disponível', () async {
      when(() => mockLocal.getActiveGame())
          .thenReturn(tGameStateModel);

      final result = await sut.getMatch('match-abc-123');

      expect(result, isA<Right<Failure, GameStateEntity>>());
      verifyNever(() => mockRemote.getMatch(any()));
    });

    test('deve buscar remoto se cache não tem o match', () async {
      arrangeConnected();
      when(() => mockLocal.getActiveGame()).thenReturn(null);
      when(() => mockRemote.getMatch(any()))
          .thenAnswer((_) async => tGameStateModel);
      when(() => mockLocal.cacheActiveGame(any()))
          .thenAnswer((_) async {});

      final result = await sut.getMatch('match-abc-123');

      expect(result, isA<Right<Failure, GameStateEntity>>());
      verify(() => mockRemote.getMatch('match-abc-123')).called(1);
    });

    test(
        'deve retornar MatchNotFoundFailure '
        'quando Supabase diz not found', () async {
      arrangeConnected();
      when(() => mockLocal.getActiveGame()).thenReturn(null);
      when(() => mockRemote.getMatch(any()))
          .thenThrow(const SupabaseException('not found'));

      final result = await sut.getMatch('inexistente');

      result.fold(
        (f) => expect(f, isA<MatchNotFoundFailure>()),
        (_) => fail('Esperava Left'),
      );
    });
  });

  group('updateMatch', () {
    test('deve atualizar cache local em modo offline', () async {
      when(() => mockLocal.cacheActiveGame(any()))
          .thenAnswer((_) async {});

      final entity = GameMapper.toEntity(tOfflineGameStateModel);
      final result = await sut.updateMatch(entity);

      expect(result, isA<Right<Failure, GameStateEntity>>());
    });
  });

  group('submitMove', () {
    test('deve chamar RPC via remote e atualizar cache', () async {
      arrangeConnected();
      when(
        () => mockRemote.submitMove(
          matchId: any(named: 'matchId'),
          playerId: any(named: 'playerId'),
          move: any(named: 'move'),
          newState: any(named: 'newState'),
        ),
      ).thenAnswer((_) async {});
      when(() => mockLocal.cacheActiveGame(any()))
          .thenAnswer((_) async {});

      final entity = GameMapper.toEntity(tGameStateModel);
      final result = await sut.submitMove(
        matchId: 'match-abc-123',
        playerId: 'player-1',
        move: tPawnMoveModel,
        newState: entity,
      );

      expect(result, isA<Right<Failure, Unit>>());
      verify(
        () => mockRemote.submitMove(
          matchId: 'match-abc-123',
          playerId: 'player-1',
          move: tPawnMoveModel,
          newState: entity,
        ),
      ).called(1);
    });

    test('deve salvar apenas localmente em modo offline', () async {
      when(() => mockLocal.cacheActiveGame(any()))
          .thenAnswer((_) async {});

      final entity = GameMapper.toEntity(tOfflineGameStateModel);
      final result = await sut.submitMove(
        matchId: 'offline-match',
        playerId: 'human-1',
        move: tPawnMoveModel,
        newState: entity,
      );

      expect(result, isA<Right<Failure, Unit>>());
      verifyNever(
        () => mockRemote.submitMove(
          matchId: any(named: 'matchId'),
          playerId: any(named: 'playerId'),
          move: any(named: 'move'),
          newState: any(named: 'newState'),
        ),
      );
    });
  });

  group('getMovesFrom', () {
    test('deve retornar lista de movimentos', () async {
      arrangeConnected();
      when(() => mockRemote.getMovesFrom(any(), any()))
          .thenAnswer((_) async => [tPawnMoveModel]);

      final result = await sut.getMovesFrom('match-abc-123', 0);

      result.fold(
        (_) => fail('Esperava Right'),
        (moves) => expect(moves.length, 1),
      );
    });
  });

  group('resignMatch', () {
    test('deve chamar remote e limpar cache', () async {
      arrangeConnected();
      when(() => mockRemote.resignMatch(any(), any()))
          .thenAnswer((_) async {});
      when(() => mockLocal.clearActiveGame())
          .thenAnswer((_) async {});

      final result = await sut.resignMatch(
        'match-abc-123',
        'player-1',
      );

      expect(result, isA<Right<Failure, Unit>>());
      verify(() => mockLocal.clearActiveGame()).called(1);
    });
  });

  group('watchMatch', () {
    test('deve emitir entity via stream', () async {
      when(() => mockRemote.watchMatch(any())).thenAnswer(
        (_) => Stream.value(tGameStateModel),
      );
      when(() => mockLocal.cacheActiveGame(any()))
          .thenAnswer((_) async {});

      final stream = sut.watchMatch('match-abc-123');
      final result = await stream.first;

      result.fold(
        (_) => fail('Esperava Right'),
        (entity) {
          expect(entity.matchId, 'match-abc-123');
          expect(entity.mode, GameMode.casual);
        },
      );
    });
  });
}
