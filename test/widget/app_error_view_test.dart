import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/widgets/app_button.dart';
import 'package:quoridor/core/widgets/app_error_view.dart';

void main() {
  group('AppErrorView', () {
    testWidgets(
      'deve exibir mensagem da failure',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: AppErrorView(
                failure: NetworkFailure(),
              ),
            ),
          ),
        );

        expect(find.text('Sem conexão com a internet'), findsOneWidget);
      },
    );

    testWidgets(
      'deve exibir botão de retry quando onRetry fornecido',
      (tester) async {
        var retried = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppErrorView(
                failure: const ServerFailure('Erro interno'),
                onRetry: () => retried = true,
              ),
            ),
          ),
        );

        expect(find.byType(AppButton), findsOneWidget);
        await tester.tap(find.byType(AppButton));
        expect(retried, isTrue);
      },
    );

    testWidgets(
      'deve ocultar botão de retry quando onRetry é null',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: AppErrorView(
                failure: NetworkFailure(),
              ),
            ),
          ),
        );

        expect(find.byType(AppButton), findsNothing);
      },
    );

    testWidgets(
      'construtor unknown deve exibir mensagem genérica',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: AppErrorView.unknown()),
          ),
        );

        expect(find.text('Algo deu errado'), findsOneWidget);
      },
    );
  });
}
