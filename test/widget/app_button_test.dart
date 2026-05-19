import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/widgets/app_button.dart';

void main() {
  group('AppButton', () {
    testWidgets(
      'deve exibir label e chamar onPressed ao tocar',
      (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppButton(
                label: 'Confirmar',
                onPressed: () => tapped = true,
              ),
            ),
          ),
        );

        expect(find.text('Confirmar'), findsOneWidget);
        await tester.tap(find.byType(AppButton));
        expect(tapped, isTrue);
      },
    );

    testWidgets(
      'deve exibir loading e desabilitar onPressed quando isLoading',
      (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppButton(
                label: 'Salvar',
                onPressed: () => tapped = true,
                isLoading: true,
              ),
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.tap(find.byType(AppButton));
        expect(tapped, isFalse);
      },
    );

    testWidgets(
      'deve renderizar variante secondary como OutlinedButton',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppButton(
                label: 'Cancelar',
                onPressed: () {},
                variant: AppButtonVariant.secondary,
              ),
            ),
          ),
        );

        expect(find.byType(OutlinedButton), findsOneWidget);
      },
    );

    testWidgets(
      'deve renderizar variante ghost como TextButton',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppButton(
                label: 'Ignorar',
                onPressed: () {},
                variant: AppButtonVariant.ghost,
              ),
            ),
          ),
        );

        expect(find.byType(TextButton), findsOneWidget);
      },
    );
  });
}
