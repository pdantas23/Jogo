import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/services/analytics_service.dart';
import 'package:quoridor/core/services/feature_flag_service.dart';

void main() {
  group('FeatureFlagService defaults', () {
    test('ranked_matchmaking default é true', () {
      expect(
        FeatureFlagService.defaults['ranked_matchmaking'],
        isTrue,
      );
    });

    test('tournament_mode default é false', () {
      expect(
        FeatureFlagService.defaults['tournament_mode'],
        isFalse,
      );
    });

    test('skins_store default é false', () {
      expect(
        FeatureFlagService.defaults['skins_store'],
        isFalse,
      );
    });

    test('offline_bot default é true', () {
      expect(
        FeatureFlagService.defaults['offline_bot'],
        isTrue,
      );
    });

    test('todos os defaults estão definidos', () {
      final keys = [
        'ranked_matchmaking',
        'casual_matchmaking',
        'offline_bot',
        'tournament_mode',
        'skins_store',
        'spectator_mode',
      ];

      for (final key in keys) {
        expect(
          FeatureFlagService.defaults.containsKey(key),
          isTrue,
          reason: 'Default missing for: $key',
        );
      }
    });
  });

  group('AnalyticsEvent', () {
    test('todos os eventos obrigatórios existem', () {
      // Verifica que o enum tem todos os eventos necessários
      final eventNames = AnalyticsEvent.values.map((e) => e.name);

      expect(eventNames, contains('appOpen'));
      expect(eventNames, contains('matchStarted'));
      expect(eventNames, contains('matchFinished'));
      expect(eventNames, contains('moveMade'));
      expect(eventNames, contains('queueJoined'));
      expect(eventNames, contains('settingsChanged'));
      expect(eventNames, contains('loginCompleted'));
    });
  });
}
