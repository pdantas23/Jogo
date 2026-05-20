import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quoridor/core/providers/core_providers.dart';
import 'package:quoridor/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:quoridor/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';
import 'package:quoridor/features/auth/domain/usecases/get_current_user.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_anonymous.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_with_apple.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_with_email_password.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:quoridor/features/auth/domain/usecases/sign_out.dart';
import 'package:quoridor/features/auth/domain/usecases/upgrade_with_email.dart';
import 'package:quoridor/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_notifier.dart';

// ---------------------------------------------------------------------------
// Infraestrutura
// ---------------------------------------------------------------------------

/// DataSource remoto de autenticação.
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
);

/// Repositório de autenticação.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    remote: ref.watch(authRemoteDataSourceProvider),
    network: ref.watch(networkInfoProvider),
  ),
);

// ---------------------------------------------------------------------------
// Use cases
// ---------------------------------------------------------------------------

/// Use case: login anônimo automático.
final signInAnonymousProvider = Provider<SignInAnonymous>(
  (ref) => SignInAnonymous(ref.watch(authRepositoryProvider)),
);

/// Use case: login via Google.
final signInWithGoogleProvider = Provider<SignInWithGoogle>(
  (ref) => SignInWithGoogle(ref.watch(authRepositoryProvider)),
);

/// Use case: login via Apple.
final signInWithAppleProvider = Provider<SignInWithApple>(
  (ref) => SignInWithApple(ref.watch(authRepositoryProvider)),
);

/// Use case: login com email + senha.
final signInWithEmailPasswordProvider = Provider<SignInWithEmailPassword>(
  (ref) => SignInWithEmailPassword(ref.watch(authRepositoryProvider)),
);

/// Use case: upgrade de conta anônima para registrada.
final upgradeWithEmailProvider = Provider<UpgradeWithEmail>(
  (ref) => UpgradeWithEmail(ref.watch(authRepositoryProvider)),
);

/// Use case: encerrar sessão.
final signOutProvider = Provider<SignOut>(
  (ref) => SignOut(ref.watch(authRepositoryProvider)),
);

/// Use case: usuário atual (pontual).
final getCurrentUserProvider = Provider<GetCurrentUser>(
  (ref) => GetCurrentUser(ref.watch(authRepositoryProvider)),
);

/// Use case: stream de estado de autenticação.
final watchAuthStateProvider = Provider<WatchAuthState>(
  (ref) => WatchAuthState(ref.watch(authRepositoryProvider)),
);

// ---------------------------------------------------------------------------
// Providers expostos à UI
// ---------------------------------------------------------------------------

/// Stream do usuário atual em tempo real.
///
/// Emite `null` após logout. Após a SplashScreen nunca deve ser null
/// em uso normal — o usuário anônimo é criado automaticamente.
final currentUserProvider = StreamProvider<UserEntity?>(
  (ref) => ref
      .watch(watchAuthStateProvider)
      .call()
      .map((either) => either.fold((_) => null, (user) => user)),
);

/// Notifier para ações de autenticação.
///
/// Expõe [AuthState] com o resultado da última operação.
/// Não substituir por [currentUserProvider] — propósitos distintos.
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(
    signInAnonymous: ref.watch(signInAnonymousProvider),
    signInWithGoogle: ref.watch(signInWithGoogleProvider),
    signInWithApple: ref.watch(signInWithAppleProvider),
    signInWithEmailPassword:
        ref.watch(signInWithEmailPasswordProvider),
    upgradeWithEmail: ref.watch(upgradeWithEmailProvider),
    signOut: ref.watch(signOutProvider),
  ),
);
