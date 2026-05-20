import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/auth/presentation/widgets/auth_form_field.dart';

/// Tela mínima para testar validação de formulário.
class _TestFormScreen extends StatefulWidget {
  const _TestFormScreen({required this.validator, required this.label});

  final String? Function(String?) validator;
  final String label;

  @override
  State<_TestFormScreen> createState() => _TestFormScreenState();
}

class _TestFormScreenState extends State<_TestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              AuthFormField(
                label: widget.label,
                controller: _controller,
                validator: widget.validator,
              ),
              ElevatedButton(
                key: const Key('submit_button'),
                onPressed: () => _formKey.currentState?.validate(),
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  group('validateEmail', () {
    testWidgets('mostra erro para email vazio', (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Email',
          validator: validateEmail,
        ),
      );

      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Email obrigatório'), findsOneWidget);
    });

    testWidgets('mostra erro para email inválido sem @', (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Email',
          validator: validateEmail,
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'invalido');
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Email inválido'), findsOneWidget);
    });

    testWidgets('mostra erro para email sem domínio', (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Email',
          validator: validateEmail,
        ),
      );

      await tester.enterText(
        find.byType(TextFormField),
        'usuario@',
      );
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Email inválido'), findsOneWidget);
    });

    testWidgets('não mostra erro para email válido', (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Email',
          validator: validateEmail,
        ),
      );

      await tester.enterText(
        find.byType(TextFormField),
        'usuario@example.com',
      );
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Email obrigatório'), findsNothing);
      expect(find.text('Email inválido'), findsNothing);
    });
  });

  group('validatePassword', () {
    testWidgets('mostra erro para senha vazia', (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Senha',
          validator: validatePassword,
        ),
      );

      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Senha obrigatória'), findsOneWidget);
    });

    testWidgets('mostra erro para senha com menos de 8 chars',
        (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Senha',
          validator: validatePassword,
        ),
      );

      await tester.enterText(find.byType(TextFormField), '1234567');
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Mínimo de 8 caracteres'), findsOneWidget);
    });

    testWidgets('mostra erro para senha com exatamente 7 chars',
        (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Senha',
          validator: validatePassword,
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'abc1234');
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Mínimo de 8 caracteres'), findsOneWidget);
    });

    testWidgets('não mostra erro para senha com 8 ou mais chars',
        (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Senha',
          validator: validatePassword,
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'senha123');
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Senha obrigatória'), findsNothing);
      expect(find.text('Mínimo de 8 caracteres'), findsNothing);
    });
  });

  group('validateUsername', () {
    testWidgets('mostra erro para username vazio', (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Username',
          validator: validateUsername,
        ),
      );

      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Nome de usuário obrigatório'), findsOneWidget);
    });

    testWidgets('mostra erro para username com menos de 3 chars',
        (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Username',
          validator: validateUsername,
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'ab');
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Mínimo de 3 caracteres'), findsOneWidget);
    });

    testWidgets('não mostra erro para username válido', (tester) async {
      await tester.pumpWidget(
        _TestFormScreen(
          label: 'Username',
          validator: validateUsername,
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'playerone');
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();

      expect(find.text('Nome de usuário obrigatório'), findsNothing);
      expect(find.text('Mínimo de 3 caracteres'), findsNothing);
    });
  });

  group('AuthFormField', () {
    testWidgets('renderiza campo com label correto', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AuthFormField(
              label: 'Email',
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      expect(find.text('Email'), findsOneWidget);
    });

    testWidgets('campo de senha exibe ícone de visibilidade',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AuthFormField(
              label: 'Senha',
              controller: TextEditingController(),
              isPassword: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });

    testWidgets('toca ícone de visibilidade alterna exibição da senha',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AuthFormField(
              label: 'Senha',
              controller: TextEditingController(),
              isPassword: true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });
  });
}
