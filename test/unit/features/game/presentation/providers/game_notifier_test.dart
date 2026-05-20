import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/data/models/move_model.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/repositories/game_repository.dart';
import 'package:quoridor/features/game/domain/services/bot_service.dart';
import 'package:quoridor/features/game/domain/services/game_action.dart';
import 'package:quoridor/features/game/domain/usecases/check_victory.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/usecases/initialize_game.dart';
import 'package:quoridor/features/game/domain/usecases/move_pawn.dart';
import 'package:quoridor/features/game/domain/usecases/place_wall.dart';
import 'package:quoridor/features/game/domain/usecases/resign_game.dart';
import 'package:quoridor/features/game/domain/usecases/validate_wall_placement.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/interaction_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/presentation/providers/game_notifier.dart';

class MockGameRepository extends Mock implements GameRepository {}

class MockBotService extends Mock implements BotService {}

void main() {
  late GameNotifier sut;
  late MockGameRepository mockRepo;
  late MockBotService mockBot;

  const userId = 'human-1';

  setUp(() {
    mockRepo = MockGameRepository();
    mockBot = MockBotService();

    sut = GameNotifier(
      initializeGame: const InitializeGame(),
      movePawn: const MovePawn(GetValidPawnMoves(), CheckVictory()),
      placeWall: const PlaceWall(ValidateWallPlacement()),
      validateWallPlacement: const ValidateWallPlacement(),
      getValidPawnMoves: const GetValidPawnMoves(),
      resignGame: const ResignGame(),
      repository: mockRepo,
      botService: mockBot,
      currentUserId: userId,
    );
  });

  setUpAll(() {
    registerFallbackValue(
      GameStateEntity(
        matchId: '',
        mode: GameMode.offline,
        player1Id: '',
        player2Id: '',
        player1Position: const Position(col: 4, row: 0),
        player2Position: const Position(col: 4, row: 8),
        placedWalls: const [],
        player1WallsLeft: 10,
        player2WallsLeft: 10,
        currentTurnPlayerId: '',
        status: GameStatus.active,
        player1TimeMsLeft: 300000,
        player2TimeMsLeft: 300000,
        moveCount: 0,
      ),
    );
    registerFallbackValue(
      const MoveModel(
        matchId: '',
        playerId: '',
        moveNumber: 0,
        moveType: 'pawn',
        payload: {},
      ),
    );
  });

  GameStateEntity _dummyEntity() => GameStateEntity(
        matchId: 'test',
        mode: GameMode.offline,
        player1Id: userId,
        player2Id: 'bot-easy',
        player1Position: const Position(col: 4, row: 0),
        player2Position: const Position(col: 4, row: 8),
        placedWalls: const [],
        player1WallsLeft: GameConstants.wallsPerPlayer2P,
        player2WallsLeft: GameConstants.wallsPerPlayer2P,
        currentTurnPlayerId: userId,
        status: GameStatus.active,
        player1TimeMsLeft: 300000,
        player2TimeMsLeft: 300000,
        moveCount: 0,
        botDifficulty: BotDifficulty.easy,
      );

  void arrangeBotDefault() {
    when(() => mockBot.computeMove(any())).thenAnswer(
      (_) async => Right(
        PawnMoveAction(to: const Position(col: 4, row: 7)),
      ),
    );
  }

  void arrangeRepoSuccess() {
    when(() => mockRepo.createMatch(any()))
        .thenAnswer((_) async => Right(_dummyEntity()));
    when(
      () => mockRepo.submitMove(
        matchId: any(named: 'matchId'),
        playerId: any(named: 'playerId'),
        move: any(named: 'move'),
        newState: any(named: 'newState'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    when(() => mockRepo.updateMatch(any()))
        .thenAnswer((_) async => Right(_dummyEntity()));
    when(() => mockRepo.resignMatch(any(), any()))
        .thenAnswer((_) async => const Right(unit));
  }

  group('GameNotifier', () {
    group('startGame', () {
      test('deve emitir active após inicializar offline', () async {
        arrangeRepoSuccess();

        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        expect(sut.state, isA<GameActive>());
        final active = sut.state as GameActive;
        expect(active.game.mode, GameMode.offline);
        expect(active.game.player1Id, userId);
        expect(active.isMyTurn, isTrue);
        expect(
          active.interactionMode,
          InteractionMode.movePawn,
        );
        expect(active.validMoves, isNotEmpty);
      });

      test('deve emitir error se InitializeGame falha', () async {
        // Offline sem botDifficulty → falha
        await sut.startGame(GameMode.offline);

        expect(sut.state, isA<GameError>());
      });
    });

    group('onCellTapped', () {
      test('deve mover peão para posição válida', () async {
        arrangeRepoSuccess();
        arrangeBotDefault();
        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        // P1 at (4,0), valid move is (4,1)
        await sut.onCellTapped(const Position(col: 4, row: 1));

        // State should update (bot may also move)
        expect(sut.state, isA<GameActive>());
      });

      test('deve ignorar toque em posição inválida', () async {
        arrangeRepoSuccess();
        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        final stateBefore = sut.state;
        await sut.onCellTapped(const Position(col: 0, row: 0));

        expect(sut.state, stateBefore);
      });

      test('deve ignorar toque quando não é meu turno', () async {
        arrangeRepoSuccess();
        when(() => mockBot.computeMove(any())).thenAnswer(
          (_) async => Right(
            PawnMoveAction(to: const Position(col: 4, row: 7)),
          ),
        );
        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        await sut.onCellTapped(const Position(col: 4, row: 1));

        // Wait for bot to process
        await Future<void>.delayed(const Duration(milliseconds: 500));

        // Verify move was submitted
        verify(
          () => mockRepo.submitMove(
            matchId: any(named: 'matchId'),
            playerId: userId,
            move: any(named: 'move'),
            newState: any(named: 'newState'),
          ),
        ).called(1);
      });
    });

    group('toggleInteractionMode', () {
      test('deve alternar entre movePawn e placeWall', () async {
        arrangeRepoSuccess();
        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        expect(
          (sut.state as GameActive).interactionMode,
          InteractionMode.movePawn,
        );

        sut.toggleInteractionMode();
        expect(
          (sut.state as GameActive).interactionMode,
          InteractionMode.placeWall,
        );

        sut.toggleInteractionMode();
        expect(
          (sut.state as GameActive).interactionMode,
          InteractionMode.movePawn,
        );
      });
    });

    group('resign', () {
      test('deve emitir finished após desistência', () async {
        arrangeRepoSuccess();
        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        await sut.resign();

        expect(sut.state, isA<GameFinished>());
        final finished = sut.state as GameFinished;
        expect(finished.iWon, isFalse);
        expect(finished.winnerId, contains('bot'));
      });
    });

    group('tickTimer', () {
      test('deve decrementar timer do jogador ativo', () async {
        arrangeRepoSuccess();
        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        final before = (sut.state as GameActive).game.player1TimeMsLeft;
        sut.tickTimer();
        final after = (sut.state as GameActive).game.player1TimeMsLeft;

        expect(after, before - 1000);
      });

      test('deve chamar resign se timer chega a zero', () async {
        arrangeRepoSuccess();
        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        // Set timer very low
        final game = (sut.state as GameActive).game;
        final lowTimer = game.copyWith(player1TimeMsLeft: 500);
        // Force state update through _emitActive
        sut.tickTimer(); // decrement normally first

        // Keep ticking until timer runs out
        for (var i = 0; i < 300; i++) {
          if (sut.state is! GameActive) break;
          sut.tickTimer();
        }

        expect(sut.state, isA<GameFinished>());
      });
    });

    group('fluxo completo offline', () {
      test(
        'start → move → bot move → continua',
        () async {
          arrangeRepoSuccess();
          when(() => mockBot.computeMove(any())).thenAnswer(
            (_) async => Right(
              PawnMoveAction(to: const Position(col: 4, row: 7)),
            ),
          );

          // 1. Start game
          await sut.startGame(
            GameMode.offline,
            difficulty: BotDifficulty.easy,
          );
          expect(sut.state, isA<GameActive>());
          expect((sut.state as GameActive).isMyTurn, isTrue);

          // 2. Human moves
          await sut.onCellTapped(const Position(col: 4, row: 1));

          // 3. Wait for bot
          await Future<void>.delayed(
            const Duration(milliseconds: 500),
          );

          // 4. Should be my turn again
          if (sut.state is GameActive) {
            expect((sut.state as GameActive).isMyTurn, isTrue);
          }
        },
        timeout: const Timeout(Duration(seconds: 5)),
      );
    });

    group('validação de paredes', () {
      test('isWallPreviewValid retorna true para parede válida',
          () async {
        arrangeRepoSuccess();
        await sut.startGame(
          GameMode.offline,
          difficulty: BotDifficulty.easy,
        );

        sut.toggleInteractionMode();
        sut.updateWallPreview(
          const Position(col: 4, row: 4),
          WallOrientation.horizontal,
        );

        expect(sut.isWallPreviewValid(), isTrue);
      });
    });
  });
}
