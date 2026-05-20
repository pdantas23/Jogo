import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/features/game/presentation/providers/game_notifier.dart';
import 'package:quoridor/features/game/presentation/providers/game_provider.dart';

/// Stream que emite a cada segundo para decrementar o timer.
///
/// Pausa quando não é turno do jogador ou estado não é active.
/// Ao zerar, chama resign() automaticamente.
final AutoDisposeStreamProvider<int> timerProvider =
    StreamProvider.autoDispose<int>((ref) {
  final gameState = ref.watch(gameNotifierProvider);

  return gameState.maybeWhen(
    active: (game, _, _, _, _, _) {
      if (!game.isActive) return const Stream<int>.empty();

      final controller = StreamController<int>();
      var elapsed = 0;

      final timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) {
          elapsed++;
          ref.read(gameNotifierProvider.notifier).tickTimer();
          controller.add(elapsed);
        },
      );

      ref.onDispose(() {
        timer.cancel();
        unawaited(controller.close());
      });

      return controller.stream;
    },
    orElse: () => const Stream<int>.empty(),
  );
});
