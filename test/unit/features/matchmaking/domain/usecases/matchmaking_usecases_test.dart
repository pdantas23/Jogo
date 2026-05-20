import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';
import 'package:quoridor/features/matchmaking/domain/repositories/matchmaking_repository.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/create_private_room.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/join_private_room.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/join_queue.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/leave_queue.dart';

class MockMatchmakingRepository extends Mock
    implements MatchmakingRepository {}

void main() {
  late MockMatchmakingRepository mockRepo;

  final tRegisteredUser = UserEntity(
    id: 'user-1',
    isAnonymous: false,
    elo: 1200,
    wins: 5,
    losses: 3,
    createdAt: DateTime(2024),
    username: 'testuser',
  );

  final tAnonymousUser = UserEntity(
    id: 'anon-1',
    isAnonymous: true,
    elo: 1000,
    wins: 0,
    losses: 0,
    createdAt: DateTime(2024),
  );

  final tMatch = MatchEntity(
    id: 'match-1',
    player1Id: 'user-1',
    status: GameStatus.waiting,
    mode: GameMode.casual,
    createdAt: DateTime.now(),
    roomCode: 'ABC123',
  );

  setUp(() => mockRepo = MockMatchmakingRepository());

  setUpAll(() {
    registerFallbackValue(GameMode.casual);
    registerFallbackValue(
      MatchEntity(
        id: '',
        player1Id: '',
        status: GameStatus.waiting,
        mode: GameMode.casual,
        createdAt: DateTime(2024),
      ),
    );
  });

  void arrangeJoinQueueSuccess() {
    when(
      () => mockRepo.joinQueue(
        playerId: any(named: 'playerId'),
        elo: any(named: 'elo'),
        mode: any(named: 'mode'),
      ),
    ).thenAnswer((_) async => const Right(unit));
  }

  group('JoinQueue', () {
    test('deve permitir registered em ranked', () async {
      arrangeJoinQueueSuccess();

      final sut = JoinQueue(mockRepo);
      final result = await sut(
        user: tRegisteredUser,
        mode: GameMode.ranked,
      );

      expect(result.isRight(), isTrue);
    });

    test('deve bloquear anônimo em ranked', () async {
      final sut = JoinQueue(mockRepo);
      final result = await sut(
        user: tAnonymousUser,
        mode: GameMode.ranked,
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<RankedNotAllowedFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve permitir anônimo em casual', () async {
      arrangeJoinQueueSuccess();

      final sut = JoinQueue(mockRepo);
      final result = await sut(
        user: tAnonymousUser,
        mode: GameMode.casual,
      );

      expect(result.isRight(), isTrue);
    });
  });

  group('LeaveQueue', () {
    test('deve remover da fila com sucesso', () async {
      when(() => mockRepo.leaveQueue(any()))
          .thenAnswer((_) async => const Right(unit));

      final sut = LeaveQueue(mockRepo);
      final result = await sut('user-1');

      expect(result.isRight(), isTrue);
      verify(() => mockRepo.leaveQueue('user-1')).called(1);
    });
  });

  group('CreatePrivateRoom', () {
    test('deve criar sala e retornar MatchEntity', () async {
      when(() => mockRepo.createPrivateRoom(any()))
          .thenAnswer((_) async => Right(tMatch));

      final sut = CreatePrivateRoom(mockRepo);
      final result = await sut('user-1');

      result.fold(
        (_) => fail('Esperava Right'),
        (match) {
          expect(match.roomCode, 'ABC123');
          expect(match.status, GameStatus.waiting);
        },
      );
    });
  });

  group('JoinPrivateRoom', () {
    test('deve entrar na sala por código', () async {
      when(
        () => mockRepo.joinPrivateRoom(
          roomCode: any(named: 'roomCode'),
          playerId: any(named: 'playerId'),
        ),
      ).thenAnswer(
        (_) async => Right(
          tMatch.copyWith(
            player2Id: 'user-2',
            status: GameStatus.active,
          ),
        ),
      );

      final sut = JoinPrivateRoom(mockRepo);
      final result = await sut(
        roomCode: 'ABC123',
        playerId: 'user-2',
      );

      result.fold(
        (_) => fail('Esperava Right'),
        (match) {
          expect(match.player2Id, 'user-2');
          expect(match.status, GameStatus.active);
        },
      );
    });

    test(
        'deve retornar MatchNotFoundFailure '
        'para código expirado', () async {
      when(
        () => mockRepo.joinPrivateRoom(
          roomCode: any(named: 'roomCode'),
          playerId: any(named: 'playerId'),
        ),
      ).thenAnswer(
        (_) async => const Left(MatchNotFoundFailure()),
      );

      final sut = JoinPrivateRoom(mockRepo);
      final result = await sut(
        roomCode: 'EXPIRED',
        playerId: 'user-2',
      );

      result.fold(
        (f) => expect(f, isA<MatchNotFoundFailure>()),
        (_) => fail('Esperava Left'),
      );
    });
  });
}
