import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_anonymous.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_with_apple.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_with_email_password.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_out.dart';
import 'package:quoridor/features/auth/domain/usecases/upgrade_with_email.dart';

part 'auth_notifier.freezed.dart';

/// Estado das operações de autenticação (login, logout, upgrade).
///
/// Distinto do `currentUserProvider` (stream de sessão).
/// Este estado reflete apenas o resultado de uma ação pontual.
@freezed
abstract class AuthState with _$AuthState {
  /// Nenhuma operação em andamento.
  const factory AuthState.idle() = _Idle;

  /// Operação de auth em progresso.
  const factory AuthState.loading() = _Loading;

  /// Operação concluída com sucesso.
  const factory AuthState.success(UserEntity user) = _Success;

  /// Operação falhou.
  const factory AuthState.error(Failure failure) = _Error;
}

/// Notifier para ações de autenticação (sign in, sign out, upgrade).
///
/// Não é responsável por manter a sessão ativa — isso é papel do
/// `currentUserProvider`. Apenas executa ações e expõe seu estado.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({
    required SignInAnonymous signInAnonymous,
    required SignInWithGoogle signInWithGoogle,
    required SignInWithApple signInWithApple,
    required SignInWithEmailPassword signInWithEmailPassword,
    required UpgradeWithEmail upgradeWithEmail,
    required SignOut signOut,
  })  : _signInAnonymous = signInAnonymous,
        _signInWithGoogle = signInWithGoogle,
        _signInWithApple = signInWithApple,
        _signInWithEmailPassword = signInWithEmailPassword,
        _upgradeWithEmail = upgradeWithEmail,
        _signOut = signOut,
        super(const AuthState.idle());

  final SignInAnonymous _signInAnonymous;
  final SignInWithGoogle _signInWithGoogle;
  final SignInWithApple _signInWithApple;
  final SignInWithEmailPassword _signInWithEmailPassword;
  final UpgradeWithEmail _upgradeWithEmail;
  final SignOut _signOut;

  /// Cria sessão anônima. Chamado exclusivamente pela SplashScreen.
  Future<void> signInAnonymous() async {
    state = const AuthState.loading();
    final result = await _signInAnonymous();
    state = result.fold(
      AuthState.error,
      AuthState.success,
    );
  }

  /// Autentica via Google OAuth.
  Future<void> signInWithGoogle() async {
    state = const AuthState.loading();
    final result = await _signInWithGoogle();
    state = result.fold(
      AuthState.error,
      AuthState.success,
    );
  }

  /// Autentica via Apple Sign-In.
  Future<void> signInWithApple() async {
    state = const AuthState.loading();
    final result = await _signInWithApple();
    state = result.fold(
      AuthState.error,
      AuthState.success,
    );
  }

  /// Autentica com email e senha (usuário já registrado).
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();
    final result = await _signInWithEmailPassword(
      SignInWithEmailPasswordParams(email: email, password: password),
    );
    state = result.fold(
      AuthState.error,
      AuthState.success,
    );
  }

  /// Converte conta anônima em registrada via email + senha.
  ///
  /// Preserva UUID — histórico de partidas mantido.
  Future<void> upgradeWithEmail({
    required String email,
    required String password,
    required String username,
  }) async {
    state = const AuthState.loading();
    final result = await _upgradeWithEmail(
      UpgradeWithEmailParams(
        email: email,
        password: password,
        username: username,
      ),
    );
    state = result.fold(
      AuthState.error,
      AuthState.success,
    );
  }

  /// Encerra a sessão atual.
  Future<void> signOut() async {
    state = const AuthState.loading();
    final result = await _signOut();
    state = result.fold(
      AuthState.error,
      (_) => const AuthState.idle(),
    );
  }
}
