import 'package:hive_flutter/hive_flutter.dart';
import 'package:quoridor/core/config/hive_config.dart';
import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/features/game/data/models/game_state_model.dart';

/// Contrato do datasource local para partidas (Hive).
abstract interface class GameLocalDataSource {
  /// Salva partida ativa no box `active_game`.
  Future<void> cacheActiveGame(GameStateModel model);

  /// Recupera partida ativa ou `null` se não houver.
  GameStateModel? getActiveGame();

  /// Remove partida ativa do cache.
  Future<void> clearActiveGame();

  /// Salva histórico de partidas (máximo 20).
  Future<void> cacheMatchHistory(List<GameStateModel> models);

  /// Recupera histórico de partidas.
  List<GameStateModel> getMatchHistory();
}

/// Implementação usando Hive.
final class GameLocalDataSourceImpl implements GameLocalDataSource {
  const GameLocalDataSourceImpl();

  Box<Map<String, dynamic>> get _activeBox =>
      Hive.box<Map<String, dynamic>>(HiveBoxes.activeGame);

  Box<List<dynamic>> get _historyBox =>
      Hive.box<List<dynamic>>(HiveBoxes.matchHistory);

  static const _activeKey = 'current';
  static const _historyKey = 'matches';
  static const _maxHistory = 20;

  @override
  Future<void> cacheActiveGame(GameStateModel model) async {
    try {
      await _activeBox.put(_activeKey, model.toJson());
    } on Exception catch (e) {
      throw HiveException(e.toString());
    }
  }

  @override
  GameStateModel? getActiveGame() {
    try {
      final json = _activeBox.get(_activeKey);
      if (json == null) return null;
      return GameStateModel.fromJson(
        Map<String, dynamic>.from(json),
      );
    } on Exception catch (e) {
      throw HiveException(e.toString());
    }
  }

  @override
  Future<void> clearActiveGame() async {
    try {
      await _activeBox.delete(_activeKey);
    } on Exception catch (e) {
      throw HiveException(e.toString());
    }
  }

  @override
  Future<void> cacheMatchHistory(List<GameStateModel> models) async {
    try {
      final limited = models.length > _maxHistory
          ? models.sublist(0, _maxHistory)
          : models;
      final jsonList = limited.map((m) => m.toJson()).toList();
      await _historyBox.put(_historyKey, jsonList);
    } on Exception catch (e) {
      throw HiveException(e.toString());
    }
  }

  @override
  List<GameStateModel> getMatchHistory() {
    try {
      final raw = _historyBox.get(_historyKey);
      if (raw == null) return [];
      return raw
          .cast<Map<dynamic, dynamic>>()
          .map(
            (m) => GameStateModel.fromJson(
              Map<String, dynamic>.from(m),
            ),
          )
          .toList();
    } on Exception catch (e) {
      throw HiveException(e.toString());
    }
  }
}
