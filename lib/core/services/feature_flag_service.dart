import 'package:hive_flutter/hive_flutter.dart';
import 'package:quoridor/core/config/hive_config.dart';
import 'package:quoridor/core/services/logger_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Serviço de feature flags — cache local com TTL de 5 minutos.
///
/// Fallback para defaults hardcoded se Supabase indisponível.
/// Nunca crashar — sempre retorna um valor.
class FeatureFlagService {
  FeatureFlagService({required SupabaseClient supabase})
      : _supabase = supabase;

  final SupabaseClient _supabase;

  static const _ttlMinutes = 5;
  static const _cacheTimestampKey = '_cached_at';

  /// Defaults hardcoded — fallback se Supabase indisponível.
  static const Map<String, bool> defaults = {
    'ranked_matchmaking': true,
    'casual_matchmaking': true,
    'offline_bot': true,
    'tournament_mode': false,
    'skins_store': false,
    'spectator_mode': false,
  };

  /// Verifica se uma flag está habilitada.
  Future<bool> isEnabled(String key) async {
    final flags = await getAllFlags();
    return flags[key] ?? defaults[key] ?? false;
  }

  /// Retorna todas as flags (cache ou remote).
  Future<Map<String, bool>> getAllFlags() async {
    final cached = _getCached();
    if (cached != null) return cached;
    return refresh();
  }

  /// Força busca no Supabase e atualiza o cache.
  Future<Map<String, bool>> refresh() async {
    try {
      final data = await _supabase
          .from('feature_flags')
          .select('key, enabled');

      final flags = <String, bool>{...defaults};
      for (final row in data) {
        flags[row['key'] as String] = row['enabled'] as bool;
      }

      await _setCache(flags);
      return flags;
    } on Exception catch (e) {
      AppLogger.debug('[FeatureFlags] Refresh failed: $e');
      return _getCached() ?? defaults;
    }
  }

  Map<String, bool>? _getCached() {
    try {
      final box =
          Hive.box<Map<String, dynamic>>(HiveBoxes.featureFlagsCache);
      final raw = box.get('flags');
      if (raw == null) return null;

      // Verificar TTL
      final cachedAt = raw[_cacheTimestampKey] as String?;
      if (cachedAt != null) {
        final ts = DateTime.tryParse(cachedAt);
        if (ts != null &&
            DateTime.now().difference(ts).inMinutes >= _ttlMinutes) {
          return null; // Expirado
        }
      }

      final flags = <String, bool>{...defaults};
      for (final entry in raw.entries) {
        if (entry.key == _cacheTimestampKey) continue;
        if (entry.value is bool) {
          flags[entry.key] = entry.value as bool;
        }
      }
      return flags;
    } on Exception {
      return null;
    }
  }

  Future<void> _setCache(Map<String, bool> flags) async {
    try {
      final box =
          Hive.box<Map<String, dynamic>>(HiveBoxes.featureFlagsCache);
      await box.put('flags', {
        ...flags,
        _cacheTimestampKey: DateTime.now().toIso8601String(),
      });
    } on Exception catch (e) {
      AppLogger.debug('[FeatureFlags] Cache write failed: $e');
    }
  }
}
