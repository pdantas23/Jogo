import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/features/ranking/data/datasources/ranking_remote_datasource.dart';
import 'package:quoridor/features/ranking/data/repositories/ranking_repository_impl.dart';
import 'package:quoridor/features/ranking/domain/entities/ranking_entry_entity.dart';

class MockRemote extends Mock implements RankingRemoteDataSource {}

class MockNetwork extends Mock implements NetworkInfo {}

void main() {
  late RankingRepositoryImpl sut;
  late MockRemote mockRemote;
  late MockNetwork mockNetwork;

  final tProfileRow = <String, dynamic>{
    'id': 'user-1',
    'username': 'testuser',
    'avatar_url': null,
    'elo': 1200,
    'wins': 10,
    'losses': 5,
  };

  setUp(() {
    mockRemote = MockRemote();
    mockNetwork = MockNetwork();
    sut = RankingRepositoryImpl(
      remote: mockRemote,
      network: mockNetwork,
    );
  });

  void arrangeConnected() {
    when(() => mockNetwork.isConnected)
        .thenAnswer((_) async => true);
  }

  group('getLeaderboard', () {
    test('deve retornar lista paginada com rank', () async {
      arrangeConnected();
      when(
        () => mockRemote.getLeaderboard(
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => [tProfileRow]);

      final result = await sut.getLeaderboard();

      result.fold(
        (_) => fail('Esperava Right'),
        (entries) {
          expect(entries.length, 1);
          expect(entries.first.rank, 1);
          expect(entries.first.elo, 1200);
          expect(entries.first.username, 'testuser');
        },
      );
    });

    test('deve calcular rank baseado na página', () async {
      arrangeConnected();
      when(
        () => mockRemote.getLeaderboard(
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => [tProfileRow]);

      final result = await sut.getLeaderboard(page: 1);

      result.fold(
        (_) => fail('Esperava Right'),
        (entries) => expect(entries.first.rank, 21), // page 1 * 20 + 1
      );
    });

    test('deve retornar NetworkFailure quando offline', () async {
      when(() => mockNetwork.isConnected)
          .thenAnswer((_) async => false);
      final result = await sut.getLeaderboard();

      result.fold(
        (f) => expect(f, isA<NetworkFailure>()),
        (_) => fail('Esperava Left'),
      );
    });
  });

  group('getMyRank', () {
    test('deve retornar posição do jogador', () async {
      arrangeConnected();
      when(() => mockRemote.getMyRank(any()))
          .thenAnswer((_) async => 42);

      final result = await sut.getMyRank('user-1');

      result.fold(
        (_) => fail('Esperava Right'),
        (rank) => expect(rank, 42),
      );
    });
  });

  group('getPlayerProfile', () {
    test('deve retornar perfil com rank', () async {
      arrangeConnected();
      when(() => mockRemote.getPlayerProfile(any()))
          .thenAnswer((_) async => tProfileRow);
      when(() => mockRemote.getMyRank(any()))
          .thenAnswer((_) async => 5);

      final result = await sut.getPlayerProfile('user-1');

      result.fold(
        (_) => fail('Esperava Right'),
        (entry) {
          expect(entry.rank, 5);
          expect(entry.winRate, closeTo(0.667, 0.01));
        },
      );
    });

    test('deve retornar ServerFailure em erro', () async {
      arrangeConnected();
      when(() => mockRemote.getPlayerProfile(any()))
          .thenThrow(const SupabaseException('DB error'));

      final result = await sut.getPlayerProfile('user-1');

      result.fold(
        (f) => expect(f, isA<ServerFailure>()),
        (_) => fail('Esperava Left'),
      );
    });
  });

  group('updateElo', () {
    test('deve retornar changes após Edge Function', () async {
      arrangeConnected();
      when(() => mockRemote.updateElo(any())).thenAnswer(
        (_) async => {
          'player1_elo_change': 16,
          'player2_elo_change': -16,
        },
      );

      final result = await sut.updateElo('match-1');

      result.fold(
        (_) => fail('Esperava Right'),
        (changes) {
          expect(changes.p1Change, 16);
          expect(changes.p2Change, -16);
        },
      );
    });
  });
}
