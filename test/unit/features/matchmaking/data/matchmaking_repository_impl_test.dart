import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/matchmaking/data/datasources/matchmaking_remote_datasource.dart';
import 'package:quoridor/features/matchmaking/data/repositories/matchmaking_repository_impl.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';

class MockRemote extends Mock
    implements MatchmakingRemoteDataSource {}

class MockNetwork extends Mock implements NetworkInfo {}

void main() {
  late MatchmakingRepositoryImpl sut;
  late MockRemote mockRemote;
  late MockNetwork mockNetwork;

  final tMatch = MatchEntity(
    id: 'match-1',
    player1Id: 'p1',
    status: GameStatus.active,
    mode: GameMode.casual,
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockRemote = MockRemote();
    mockNetwork = MockNetwork();
    sut = MatchmakingRepositoryImpl(
      remote: mockRemote,
      network: mockNetwork,
    );
  });

  void arrangeConnected() {
    when(() => mockNetwork.isConnected)
        .thenAnswer((_) async => true);
  }

  void arrangeDisconnected() {
    when(() => mockNetwork.isConnected)
        .thenAnswer((_) async => false);
  }

  group('joinQueue', () {
    test('deve chamar remote quando online', () async {
      arrangeConnected();
      when(
        () => mockRemote.joinQueue(
          playerId: any(named: 'playerId'),
          elo: any(named: 'elo'),
          mode: any(named: 'mode'),
        ),
      ).thenAnswer((_) async {});

      final result = await sut.joinQueue(
        playerId: 'p1',
        elo: 1000,
        mode: GameMode.casual,
      );

      expect(result, const Right<Failure, Unit>(unit));
    });

    test('deve retornar NetworkFailure quando offline', () async {
      arrangeDisconnected();
      final result = await sut.joinQueue(
        playerId: 'p1',
        elo: 1000,
        mode: GameMode.casual,
      );

      result.fold(
        (f) => expect(f, isA<NetworkFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test(
        'deve retornar AlreadyInQueueFailure '
        'em duplicate', () async {
      arrangeConnected();
      when(
        () => mockRemote.joinQueue(
          playerId: any(named: 'playerId'),
          elo: any(named: 'elo'),
          mode: any(named: 'mode'),
        ),
      ).thenThrow(const SupabaseException('duplicate'));

      final result = await sut.joinQueue(
        playerId: 'p1',
        elo: 1000,
        mode: GameMode.casual,
      );

      result.fold(
        (f) => expect(f, isA<AlreadyInQueueFailure>()),
        (_) => fail('Esperava Left'),
      );
    });
  });

  group('leaveQueue', () {
    test('deve remover com sucesso', () async {
      arrangeConnected();
      when(() => mockRemote.leaveQueue(any()))
          .thenAnswer((_) async {});

      final result = await sut.leaveQueue('p1');
      expect(result.isRight(), isTrue);
    });
  });

  group('createPrivateRoom', () {
    test('deve criar sala com sucesso', () async {
      arrangeConnected();
      when(() => mockRemote.createPrivateRoom(any()))
          .thenAnswer((_) async => tMatch);

      final result = await sut.createPrivateRoom('p1');
      result.fold(
        (_) => fail('Esperava Right'),
        (match) => expect(match.id, 'match-1'),
      );
    });
  });

  group('joinPrivateRoom', () {
    test('deve entrar na sala com sucesso', () async {
      arrangeConnected();
      when(
        () => mockRemote.joinPrivateRoom(
          roomCode: any(named: 'roomCode'),
          playerId: any(named: 'playerId'),
        ),
      ).thenAnswer((_) async => tMatch);

      final result = await sut.joinPrivateRoom(
        roomCode: 'ABC123',
        playerId: 'p2',
      );

      expect(result.isRight(), isTrue);
    });

    test(
        'deve retornar MatchNotFoundFailure '
        'para sala expirada', () async {
      arrangeConnected();
      when(
        () => mockRemote.joinPrivateRoom(
          roomCode: any(named: 'roomCode'),
          playerId: any(named: 'playerId'),
        ),
      ).thenThrow(const SupabaseException('expirada'));

      final result = await sut.joinPrivateRoom(
        roomCode: 'EXPIRED',
        playerId: 'p2',
      );

      result.fold(
        (f) => expect(f, isA<MatchNotFoundFailure>()),
        (_) => fail('Esperava Left'),
      );
    });
  });

  group('watchForMatch', () {
    test('deve emitir match via stream', () async {
      when(() => mockRemote.watchForMatch(any()))
          .thenAnswer((_) => Stream.value(tMatch));

      final stream = sut.watchForMatch('p1');
      final result = await stream.first;

      result.fold(
        (_) => fail('Esperava Right'),
        (match) => expect(match?.id, 'match-1'),
      );
    });
  });
}
