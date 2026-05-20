import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/core/services/logger_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Eventos de analytics rastreados na aplicação.
enum AnalyticsEvent {
  appOpen,
  loginStarted,
  loginCompleted,
  loginFailed,
  accountUpgradeStarted,
  accountUpgradeCompleted,
  matchStarted,
  matchFinished,
  matchAbandoned,
  matchResigned,
  moveMade,
  wallsExhausted,
  botMatchStarted,
  rankingViewed,
  profileViewed,
  queueJoined,
  queueLeft,
  matchFound,
  privateRoomCreated,
  privateRoomJoined,
  settingsChanged,
}

/// Serviço de analytics — persiste em `analytics_events` via Supabase.
///
/// Batch offline: acumula em Hive quando sem rede.
/// Flush automático ao reconectar.
/// Nunca bloqueia a UI — fire-and-forget.
class AnalyticsService {
  AnalyticsService({
    required SupabaseClient supabase,
    required NetworkInfo network,
    String? userId,
  })  : _supabase = supabase,
        _network = network,
        _userId = userId;

  final SupabaseClient _supabase;
  final NetworkInfo _network;
  final String? _userId;

  static const _queueBoxName = 'analytics_queue';

  /// Registra um evento de analytics.
  ///
  /// Nunca lança exceção — erros são logados silenciosamente.
  Future<void> track(
    AnalyticsEvent event, {
    Map<String, dynamic> properties = const {},
    String? sessionId,
  }) async {
    final payload = <String, dynamic>{
      'user_id': _userId,
      'event_name': event.name,
      'properties': properties,
      'session_id': sessionId,
      'platform': 'mobile',
      'created_at': DateTime.now().toIso8601String(),
    };

    try {
      if (await _network.isConnected) {
        await _supabase.from('analytics_events').insert(payload);
      } else {
        await _enqueue(payload);
      }
    } on Exception catch (e) {
      AppLogger.debug('[Analytics] Failed to track: $e');
      await _enqueue(payload);
    }
  }

  /// Envia todos os eventos pendentes offline.
  Future<void> flushQueue() async {
    try {
      if (!await _network.isConnected) return;

      final box = await _openQueue();
      final events = box.values.toList();
      if (events.isEmpty) return;

      for (final event in events) {
        try {
          await _supabase.from('analytics_events').insert(
                Map<String, dynamic>.from(event as Map),
              );
        } on Exception catch (e) {
          AppLogger.debug('[Analytics] Flush item failed: $e');
          return; // Para no primeiro erro — tenta de novo depois
        }
      }

      await box.clear();
      AppLogger.debug(
        '[Analytics] Flushed ${events.length} events',
      );
    } on Exception catch (e) {
      AppLogger.debug('[Analytics] Flush failed: $e');
    }
  }

  Future<void> _enqueue(Map<String, dynamic> payload) async {
    try {
      final box = await _openQueue();
      await box.add(payload);
    } on Exception catch (e) {
      AppLogger.debug('[Analytics] Enqueue failed: $e');
    }
  }

  Future<Box<dynamic>> _openQueue() async {
    if (Hive.isBoxOpen(_queueBoxName)) {
      return Hive.box<dynamic>(_queueBoxName);
    }
    return Hive.openBox<dynamic>(_queueBoxName);
  }
}
