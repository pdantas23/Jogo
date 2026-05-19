import 'package:hive_flutter/hive_flutter.dart';

/// Nomes dos boxes Hive usados na aplicação.
abstract final class HiveBoxes {
  static const String activeGame = 'active_game';
  static const String matchHistory = 'match_history';
  static const String myProfile = 'my_profile';
  static const String featureFlagsCache = 'feature_flags_cache';
}

/// Inicialização do Hive e abertura dos boxes.
///
/// Deve ser chamado antes do Supabase — o cache local pode ser
/// lido offline sem depender de conexão.
abstract final class HiveConfig {
  /// Inicializa o Hive e abre todos os boxes da aplicação.
  static Future<void> initialize() async {
    await Hive.initFlutter();
    // TODO(T09): registrar TypeAdapters dos models antes de abrir os boxes
    await Future.wait([
      Hive.openBox<Map<String, dynamic>>(HiveBoxes.activeGame),
      Hive.openBox<List<dynamic>>(HiveBoxes.matchHistory),
      Hive.openBox<Map<String, dynamic>>(HiveBoxes.myProfile),
      Hive.openBox<Map<String, dynamic>>(HiveBoxes.featureFlagsCache),
    ]);
  }
}
