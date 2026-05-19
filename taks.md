# TASKS — Quoridor Mobile v1

> Fonte de verdade de execução do projeto.
> Nenhuma task deve ser iniciada sem a anterior estar 100% concluída e o Graphify atualizado.
> Última atualização: gerado no planejamento inicial da v1.

---

## VISÃO GERAL DA v1

### Modos entregues
| Modo | Auth | Ranking | Online |
|---|---|---|---|
| Offline (vs Bot — 3 dificuldades) | Anônimo automático | ❌ | ❌ |
| Casual | Anônimo automático | ❌ | ✅ |
| Ranked | Registrado obrigatório | ✅ | ✅ |

### Modelo de identidade
```
App abre → signInAnonymously() automático → UUID permanente → pode jogar Offline + Casual
Quer Ranked → tela de upgrade → email+senha / Google / Apple → linkIdentity() → UUID preservado
```

### Sequência obrigatória de tasks
```
T01 → T02 → T03 → T04 → T05 → T06 → T07 → T08 → T09 → T10 → T11 → T12 → T13 → T14 → T15
```

---

## T01 — Scaffold do Projeto

### Objetivo
Criar o projeto Flutter, configurar pubspec.yaml com todas as dependências,
montar a estrutura de pastas completa conforme seção 3 do CLAUDE.md,
configurar linting estrito e variáveis de ambiente.
Zero lógica de negócio — apenas infraestrutura base.

### Arquivos afetados
```
CRIAR:
  pubspec.yaml
  analysis_options.yaml
  .env
  .env.example
  .gitignore
  lib/main.dart
  lib/bootstrap.dart
  docs/graphify.json                        ← inicializar estrutura base
  supabase/migrations/                      ← pasta vazia
  supabase/functions/                       ← pasta vazia
  lib/core/                                 ← estrutura vazia com .gitkeep
  lib/features/auth/                        ← estrutura vazia
  lib/features/game/                        ← estrutura vazia
  lib/features/matchmaking/                 ← estrutura vazia
  lib/features/ranking/                     ← estrutura vazia
  lib/features/settings/                    ← estrutura vazia
  lib/l10n/app_pt.arb
  lib/l10n/app_en.arb
```

### Dependências
- Nenhuma task anterior

### pubspec.yaml — dependências completas
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # Game Engine
  flame: ^1.18.0

  # State Management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Navigation
  go_router: ^13.2.0

  # Backend
  supabase_flutter: ^2.5.0

  # Code Generation
  freezed_annotation: ^2.4.1
  json_annotation: ^4.9.0

  # Error Handling
  dartz: ^0.10.1

  # Local Storage
  hive_flutter: ^1.1.0
  shared_preferences: ^2.3.0

  # Network
  connectivity_plus: ^6.0.3

  # Environment
  flutter_dotenv: ^5.1.0

  # Observability
  sentry_flutter: ^8.3.0
  logger: ^2.4.0

  # UI / Fonts
  google_fonts: ^6.2.1
  cached_network_image: ^3.3.1

  # Auth Social
  google_sign_in: ^6.2.1
  sign_in_with_apple: ^6.1.0

  # Purchases
  in_app_purchase: ^3.2.0

  # Utils
  intl: ^0.19.0
  uuid: ^4.4.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: ^2.4.11
  freezed: ^2.5.2
  json_serializable: ^6.8.0
  riverpod_generator: ^2.4.3
  very_good_analysis: ^6.0.0
  mocktail: ^1.0.4
  patrol: ^3.10.0
```

### Critérios de conclusão
- [ ] `flutter create --org com.quoridor --project-name quoridor --platforms android,ios .`
- [ ] pubspec.yaml com todas as deps acima
- [ ] `flutter pub get` sem erros
- [ ] `analysis_options.yaml` com `very_good_analysis` + exceções para arquivos gerados
- [ ] Estrutura de pastas 100% alinhada com seção 3 do CLAUDE.md
- [ ] `.env.example` com `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SENTRY_DSN`
- [ ] `lib/main.dart` e `lib/bootstrap.dart` com estrutura mínima (sem lógica ainda)
- [ ] `flutter analyze` — zero warnings
- [ ] Graphify atualizado com status `complete` para módulo `scaffold`

### Riscos
- Incompatibilidade de versões entre `flame` e `flutter_riverpod` → testar pub get antes de avançar
- `very_good_analysis` pode conflitar com código gerado pelo `flutter create` → adicionar `# ignore_for_file` nos arquivos gerados

### Impacto arquitetural
Base de tudo. Divergência aqui (estrutura de pastas, nome de pacote) quebra todas as tasks seguintes.

---

## T02 — Core: Tema, Constantes e Erros

### Objetivo
Implementar o design system completo (cores, tipografia, espaçamento, tema),
todas as constantes do projeto, a hierarquia de Failures e as Exceptions internas.
Nenhuma dependência de Supabase ou features — código Dart puro.

### Arquivos afetados
```
CRIAR:
  lib/core/theme/app_theme.dart
  lib/core/theme/app_colors.dart
  lib/core/theme/app_typography.dart
  lib/core/theme/app_spacing.dart
  lib/core/constants/app_constants.dart
  lib/core/constants/game_constants.dart      ← BOARD_SIZE=9, WALLS_PER_PLAYER=10, etc.
  lib/core/constants/route_constants.dart
  lib/core/errors/failures.dart               ← sealed class Failure + subclasses
  lib/core/errors/exceptions.dart
  lib/core/extensions/context_extensions.dart
  lib/core/extensions/either_extensions.dart
```

### Dependências
- T01 concluída

### game_constants.dart — valores obrigatórios
```dart
const int kBoardSize = 9;
const int kWallsPerPlayer2P = 10;
const int kWallsPerPlayer4P = 5;
const int kDefaultTimerSeconds = 300;
const int kAbandonTimeoutSeconds = 60;
const double kCellSize = 56.0;         // pixels Flame
const double kWallThickness = 8.0;
const double kWallLength = kCellSize * 2 + kWallThickness;
```

### failures.dart — hierarquia completa
```dart
sealed class Failure { final String message; const Failure(this.message); }

// Rede
class NetworkFailure extends Failure { const NetworkFailure() : super('Sem conexão'); }
class TimeoutFailure extends Failure { const TimeoutFailure() : super('Tempo esgotado'); }

// Servidor
class ServerFailure extends Failure { const ServerFailure(super.message); }
class UnauthorizedFailure extends Failure { const UnauthorizedFailure() : super('Não autorizado'); }

// Auth
class SignInFailure extends Failure { const SignInFailure(super.message); }
class AccountLinkFailure extends Failure { const AccountLinkFailure(super.message); }

// Jogo
class InvalidMovementFailure extends Failure { const InvalidMovementFailure() : super('Movimento inválido'); }
class InvalidWallPlacementFailure extends Failure { const InvalidWallPlacementFailure() : super('Posição inválida'); }
class WallBlocksPathFailure extends Failure { const WallBlocksPathFailure() : super('Parede bloquearia caminho'); }
class NotYourTurnFailure extends Failure { const NotYourTurnFailure() : super('Não é sua vez'); }
class NoWallsLeftFailure extends Failure { const NoWallsLeftFailure() : super('Sem paredes restantes'); }
class MatchNotFoundFailure extends Failure { const MatchNotFoundFailure() : super('Partida não encontrada'); }

// Cache
class CacheFailure extends Failure { const CacheFailure(super.message); }
```

### Critérios de conclusão
- [ ] Todos os arquivos criados e tipados
- [ ] `AppTheme.light()` e `AppTheme.dark()` implementados com as cores do CLAUDE.md
- [ ] Todos os Failures documentados com `///`
- [ ] `flutter analyze` — zero warnings
- [ ] Testes unitários para `GameConstants` (valores corretos)
- [ ] Graphify atualizado: módulo `core/theme` e `core/errors` com status `complete`

### Riscos
- Nenhum risco técnico relevante nesta task

### Impacto arquitetural
`Failures` são usados por todas as features. Qualquer omissão aqui força edição
retroativa em tasks já concluídas.

---

## T03 — Core: Roteamento, Network e Widgets Globais

### Objetivo
Implementar o GoRouter com todas as rotas da v1, guards de autenticação,
abstração de rede (NetworkInfo), e os widgets globais reutilizáveis
(AppButton, AppLoading, AppErrorView).

### Arquivos afetados
```
CRIAR:
  lib/core/router/app_router.dart
  lib/core/router/route_guards.dart
  lib/core/network/network_info.dart
  lib/core/network/network_info_impl.dart
  lib/core/providers/core_providers.dart     ← networkInfoProvider, supabaseClientProvider
  lib/core/widgets/app_button.dart
  lib/core/widgets/app_loading.dart
  lib/core/widgets/app_error_view.dart
  lib/core/widgets/app_avatar.dart
  lib/core/services/logger_service.dart
```

### Rotas da v1
```dart
/                   → SplashScreen (verifica auth, redireciona)
/home               → HomeScreen (seleção de modo)
/game/offline       → GameScreen (mode: offline, difficulty: easy|medium|hard)
/game/casual        → GameScreen (mode: casual)
/game/ranked        → GameScreen (mode: ranked) [guard: registrado]
/matchmaking        → MatchmakingScreen
/ranking            → RankingScreen
/settings           → SettingsScreen
/auth/login         → LoginScreen
/auth/register      → RegisterScreen
/auth/upgrade       → UpgradeAccountScreen (anônimo → registrado)
```

### Guards
```dart
// ranked só para registrados
// /auth/* redireciona para /home se já autenticado
// todas as outras rotas: anônimo é suficiente
```

### Dependências
- T01, T02 concluídas

### Critérios de conclusão
- [ ] GoRouter configurado com todas as rotas acima
- [ ] Guards implementados e testados
- [ ] `NetworkInfo` com implementação usando `connectivity_plus`
- [ ] `supabaseClientProvider` declarado (client ainda não inicializado — isso é T04)
- [ ] `AppButton`, `AppLoading`, `AppErrorView` com variantes (primary, secondary, ghost)
- [ ] `LoggerService` com níveis debug/info/warning/error
- [ ] `flutter analyze` — zero warnings
- [ ] Testes de widget para `AppButton` e `AppErrorView`
- [ ] Graphify atualizado

### Riscos
- GoRouter redirect loop se guard não tratar estado de carregamento do auth
  → usar `loading state` no redirect para retornar `null` enquanto auth resolve

### Impacto arquitetural
Rotas são referenciadas por todas as features. `RouteConstants` deve estar 100%
definido antes de qualquer feature implementar navegação.

---

## T04 — Core: Supabase + Bootstrap + Hive

### Objetivo
Inicializar Supabase, Hive e Sentry no bootstrap da aplicação.
Configurar variáveis de ambiente. Criar a estrutura base do banco de dados
(migrations SQL completas).

### Arquivos afetados
```
CRIAR:
  lib/core/config/supabase_config.dart
  lib/core/config/app_config.dart             ← lê .env
  lib/core/config/hive_config.dart
  lib/bootstrap.dart                          ← MODIFICAR: adicionar inicializações
  supabase/migrations/001_initial_schema.sql
  supabase/migrations/002_rls_policies.sql
  supabase/migrations/003_indexes.sql
  supabase/migrations/004_realtime_config.sql
```

### bootstrap.dart — sequência de inicialização
```dart
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await AppConfig.initialize();
  await HiveConfig.initialize();           // registra adapters, abre boxes
  await SupabaseConfig.initialize();       // Supabase.initialize(url, anonKey)
  await SentryFlutter.init(...);
  runApp(ProviderScope(child: App()));
}
```

### SQL — schema completo (001_initial_schema.sql)
```sql
-- profiles
CREATE TABLE profiles (
  id            UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username      TEXT UNIQUE,               -- NULL para anônimos
  email         TEXT UNIQUE,               -- NULL para anônimos
  avatar_url    TEXT,
  elo           INTEGER NOT NULL DEFAULT 1000,
  wins          INTEGER NOT NULL DEFAULT 0,
  losses        INTEGER NOT NULL DEFAULT 0,
  draws         INTEGER NOT NULL DEFAULT 0,
  is_anonymous  BOOLEAN NOT NULL DEFAULT true,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- trigger: cria profile automaticamente ao criar usuário
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, is_anonymous)
  VALUES (NEW.id, NEW.raw_user_meta_data->>'provider' = 'anonymous' OR NEW.raw_user_meta_data->>'provider' IS NULL);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- matches
CREATE TABLE matches (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  player1_id        UUID NOT NULL REFERENCES profiles(id),
  player2_id        UUID REFERENCES profiles(id),
  status            TEXT NOT NULL DEFAULT 'waiting'
                    CHECK (status IN ('waiting','active','finished','abandoned')),
  mode              TEXT NOT NULL DEFAULT 'casual'
                    CHECK (mode IN ('offline','casual','ranked')),
  room_code         TEXT UNIQUE,
  winner_id         UUID REFERENCES profiles(id),
  board_state       JSONB NOT NULL DEFAULT '{}',
  current_turn      UUID REFERENCES profiles(id),
  time_control_s    INTEGER NOT NULL DEFAULT 300,
  p1_time_left_ms   INTEGER NOT NULL DEFAULT 300000,
  p2_time_left_ms   INTEGER NOT NULL DEFAULT 300000,
  bot_difficulty    TEXT CHECK (bot_difficulty IN ('easy','medium','hard')),
  started_at        TIMESTAMPTZ,
  finished_at       TIMESTAMPTZ,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- moves
CREATE TABLE moves (
  id            BIGSERIAL PRIMARY KEY,
  match_id      UUID NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  player_id     UUID NOT NULL REFERENCES profiles(id),
  move_number   INTEGER NOT NULL,
  move_type     TEXT NOT NULL CHECK (move_type IN ('pawn','wall')),
  payload       JSONB NOT NULL,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(match_id, move_number)
);

-- matchmaking_queue
CREATE TABLE matchmaking_queue (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  player_id   UUID NOT NULL UNIQUE REFERENCES profiles(id),
  elo         INTEGER NOT NULL,
  mode        TEXT NOT NULL CHECK (mode IN ('casual','ranked')),
  joined_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- analytics_events
CREATE TABLE analytics_events (
  id            BIGSERIAL PRIMARY KEY,
  user_id       UUID REFERENCES profiles(id),
  event_name    TEXT NOT NULL,
  properties    JSONB DEFAULT '{}',
  session_id    TEXT,
  platform      TEXT,
  app_version   TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- feature_flags
CREATE TABLE feature_flags (
  key           TEXT PRIMARY KEY,
  enabled       BOOLEAN NOT NULL DEFAULT false,
  rollout_pct   INTEGER NOT NULL DEFAULT 0 CHECK (rollout_pct BETWEEN 0 AND 100),
  description   TEXT,
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- seed de feature flags da v1
INSERT INTO feature_flags (key, enabled, rollout_pct, description) VALUES
  ('ranked_matchmaking', true,  100, 'Matchmaking ranqueado'),
  ('casual_matchmaking', true,  100, 'Matchmaking casual'),
  ('offline_bot',        true,  100, 'Modo offline vs bot'),
  ('tournament_mode',    false, 0,   'Modo torneio (futuro)'),
  ('skins_store',        false, 0,   'Loja de skins (futuro)'),
  ('spectator_mode',     false, 0,   'Modo espectador (futuro)');
```

### Dependências
- T01, T02, T03 concluídas
- Projeto Supabase criado e credenciais em `.env`

### Critérios de conclusão
- [ ] `bootstrap.dart` inicializa tudo na ordem correta sem erros
- [ ] Migrations aplicadas no Supabase (dev)
- [ ] RLS habilitado em todas as tabelas
- [ ] Trigger de criação de profile funcionando
- [ ] Feature flags seedadas
- [ ] `supabaseClientProvider` funcional
- [ ] Hive boxes registrados e abrindo corretamente
- [ ] App sobe sem erros em Android e iOS
- [ ] Graphify atualizado: módulo `core/config` e `database` com status `complete`

### Riscos
- Trigger SQL pode falhar se `auth.users` tiver estrutura diferente na versão do Supabase
  → testar criando usuário anônimo manualmente no dashboard
- Variáveis de ambiente ausentes causam crash silencioso
  → adicionar assert em `AppConfig.initialize()` para variáveis obrigatórias

### Impacto arquitetural
Sem esta task, nenhuma feature consegue acessar Supabase. É o pré-requisito
real de todas as features.

---

## T05 — Feature: Auth — Domain + Data

### Objetivo
Implementar a camada domain e data da feature de autenticação completa:
login anônimo automático, upgrade para email+senha / Google / Apple,
e o use case de verificação de sessão atual.

### Arquivos afetados
```
CRIAR:
  lib/features/auth/domain/entities/user_entity.dart
  lib/features/auth/domain/repositories/auth_repository.dart
  lib/features/auth/domain/usecases/sign_in_anonymous.dart
  lib/features/auth/domain/usecases/sign_in_with_google.dart
  lib/features/auth/domain/usecases/sign_in_with_apple.dart
  lib/features/auth/domain/usecases/upgrade_with_email.dart       ← anônimo → registrado
  lib/features/auth/domain/usecases/sign_out.dart
  lib/features/auth/domain/usecases/get_current_user.dart
  lib/features/auth/domain/usecases/watch_auth_state.dart         ← Stream
  lib/features/auth/data/models/user_model.dart
  lib/features/auth/data/mappers/user_mapper.dart
  lib/features/auth/data/datasources/auth_remote_datasource.dart
  lib/features/auth/data/repositories/auth_repository_impl.dart
```

### UserEntity
```dart
@freezed
class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String id,
    required bool isAnonymous,
    String? username,
    String? email,
    String? avatarUrl,
    required int elo,
    required int wins,
    required int losses,
    required DateTime createdAt,
  }) = _UserEntity;

  const UserEntity._();

  bool get canPlayRanked => !isAnonymous;
  bool get canPlayCasual => true;   // anônimo e registrado
  bool get canPlayOffline => true;  // sempre
}
```

### Fluxo de upgrade de conta
```
signInAnonymously() → UUID gerado
  ↓
usuário quer jogar ranked
  ↓
UpgradeAccountScreen
  ↓
upgradeWithEmail(email, password, username) OU
signInWithGoogle() OU
signInWithApple()
  ↓
Supabase: linkIdentity() → mesmo UUID, is_anonymous = false
  ↓
UPDATE profiles SET email, username, is_anonymous = false WHERE id = UUID
```

### Dependências
- T04 concluída (Supabase inicializado)

### Critérios de conclusão
- [ ] `UserEntity` com `@freezed` e helpers `canPlayRanked`, `canPlayCasual`, `canPlayOffline`
- [ ] Todos os use cases com `call()` retornando `Either<Failure, T>`
- [ ] `WatchAuthState` retorna `Stream<Either<Failure, UserEntity?>>`
- [ ] `AuthRepositoryImpl` trata todos os erros do Supabase e converte em Failures
- [ ] Testes unitários: 90% de cobertura em use cases e repository impl
- [ ] `flutter analyze` — zero warnings
- [ ] Graphify atualizado: módulo `auth/domain` e `auth/data` com status `complete`

### Riscos
- `linkIdentity()` do Supabase pode ter comportamento diferente por provedor
  → testar os três fluxos (email, Google, Apple) manualmente no Supabase dashboard
- Apple Sign-In requer configuração de `Sign in with Apple` capability no Xcode
  → documentar pré-requisito no README

### Impacto arquitetural
`currentUserProvider` (criado em T06) depende de `WatchAuthState`.
`UserEntity.canPlayRanked` é o guard central de acesso ao modo ranked.

---

## T06 — Feature: Auth — Presentation

### Objetivo
Implementar providers Riverpod de auth, telas de login/registro/upgrade
e a lógica de inicialização automática do usuário anônimo no app launch.

### Arquivos afetados
```
CRIAR:
  lib/features/auth/presentation/providers/auth_provider.dart
  lib/features/auth/presentation/providers/auth_notifier.dart
  lib/features/auth/presentation/screens/splash_screen.dart      ← inicializa anônimo
  lib/features/auth/presentation/screens/login_screen.dart
  lib/features/auth/presentation/screens/register_screen.dart
  lib/features/auth/presentation/screens/upgrade_account_screen.dart
  lib/features/auth/presentation/widgets/google_sign_in_button.dart
  lib/features/auth/presentation/widgets/apple_sign_in_button.dart
  lib/features/auth/presentation/widgets/auth_form_field.dart

MODIFICAR:
  lib/core/router/app_router.dart            ← conectar guards ao authProvider
```

### SplashScreen — comportamento
```
App abre → SplashScreen
  → watch authProvider
  → se null (sem sessão): signInAnonymously() automático → /home
  → se UserEntity (sessão existente): /home direto
  → nunca vai para /auth/login automaticamente
```

### authProvider
```dart
// StreamProvider que expõe UserEntity? em tempo real
final currentUserProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(watchAuthStateProvider).call();
});

// StateNotifier para ações
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    signInAnonymous: ref.watch(signInAnonymousProvider),
    signInWithGoogle: ref.watch(signInWithGoogleProvider),
    signInWithApple: ref.watch(signInWithAppleProvider),
    upgradeWithEmail: ref.watch(upgradeWithEmailProvider),
    signOut: ref.watch(signOutProvider),
  );
});
```

### AuthState
```dart
@freezed
class AuthState with _$AuthState {
  const factory AuthState.idle() = _Idle;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.success(UserEntity user) = _Success;
  const factory AuthState.error(Failure failure) = _Error;
}
```

### Dependências
- T05 concluída

### Critérios de conclusão
- [ ] `currentUserProvider` expondo stream do Supabase em tempo real
- [ ] `SplashScreen` executa `signInAnonymously()` automaticamente se sem sessão
- [ ] Telas de login e registro funcionais com validação de formulário
- [ ] `UpgradeAccountScreen` com os três provedores (email, Google, Apple)
- [ ] Guard de rota `/game/ranked` funcionando (bloqueia anônimo)
- [ ] Testes de widget para formulários (validação de email, senha mínima 8 chars)
- [ ] `flutter analyze` — zero warnings
- [ ] Graphify atualizado: módulo `auth/presentation` com status `complete`

### Riscos
- Google Sign-In em iOS requer `GoogleService-Info.plist` configurado
- Apple Sign-In só funciona em dispositivo físico iOS ou Xcode Simulator com conta
  → criar mock para testes em ambiente de desenvolvimento

### Impacto arquitetural
Após esta task, o app tem identidade para todos os usuários desde o primeiro
acesso. Todas as features seguintes podem assumir que `currentUserProvider`
sempre retorna um `UserEntity` (nunca null em estado normal).

---

## T07 — Feature: Game — Domain

### Objetivo
Implementar toda a camada domain da feature de jogo: entities, value objects,
repository interface e todos os use cases incluindo a lógica de validação
BFS anti-bloqueio (executada também no client para UX instantânea).

### Arquivos afetados
```
CRIAR:
  lib/features/game/domain/entities/board_entity.dart
  lib/features/game/domain/entities/pawn_entity.dart
  lib/features/game/domain/entities/wall_entity.dart
  lib/features/game/domain/entities/game_state_entity.dart
  lib/features/game/domain/entities/bot_entity.dart               ← configuração do bot
  lib/features/game/domain/value_objects/position.dart
  lib/features/game/domain/value_objects/wall_placement.dart
  lib/features/game/domain/value_objects/player_color.dart
  lib/features/game/domain/value_objects/game_mode.dart           ← offline|casual|ranked
  lib/features/game/domain/value_objects/bot_difficulty.dart      ← easy|medium|hard
  lib/features/game/domain/repositories/game_repository.dart
  lib/features/game/domain/usecases/initialize_game.dart
  lib/features/game/domain/usecases/move_pawn.dart
  lib/features/game/domain/usecases/place_wall.dart
  lib/features/game/domain/usecases/validate_wall_placement.dart  ← BFS aqui
  lib/features/game/domain/usecases/get_valid_pawn_moves.dart
  lib/features/game/domain/usecases/check_victory.dart
  lib/features/game/domain/usecases/resign_game.dart
  lib/core/utils/pathfinding.dart                                 ← BFS reutilizável
```

### GameStateEntity — estrutura
```dart
@freezed
class GameStateEntity with _$GameStateEntity {
  const factory GameStateEntity({
    required String matchId,
    required GameMode mode,
    required String player1Id,
    required String player2Id,
    required Position player1Position,     // começa em (4, 0) — coluna e, linha 1
    required Position player2Position,     // começa em (4, 8) — coluna e, linha 9
    required List<WallEntity> placedWalls,
    required int player1WallsLeft,         // começa em 10
    required int player2WallsLeft,
    required String currentTurnPlayerId,
    required GameStatus status,            // waiting|active|finished|abandoned
    String? winnerId,
    BotDifficulty? botDifficulty,          // não nulo apenas em modo offline
    required int player1TimeMsLeft,
    required int player2TimeMsLeft,
    required int moveCount,
  }) = _GameStateEntity;
}
```

### ValidateWallPlacement — algoritmo BFS
```
Dado o tabuleiro atual + lista de paredes + nova parede proposta:
1. Adicionar nova parede ao grafo temporário
2. BFS do player1Position até qualquer célula da linha 8 (vitória J1)
3. BFS do player2Position até qualquer célula da linha 0 (vitória J2)
4. Se algum BFS não encontra caminho → retornar WallBlocksPathFailure
5. Se ambos têm caminho → parede válida

Grafo: 9×9 nós, arestas bloqueadas por paredes
Complexidade: O(81) por validação → aceitável no client
```

### Dependências
- T04 concluída (Supabase schema existe)
- T02 concluída (Failures disponíveis)

### Critérios de conclusão
- [ ] Todos os entities com `@freezed`
- [ ] `Position.create()` retornando `Either<Failure, Position>` com validação 0–8
- [ ] `ValidateWallPlacement` com BFS implementado e testado
- [ ] BFS testado com casos extremos (parede que fecha canto, parede que força desvio longo)
- [ ] `GetValidPawnMoves` retorna lista de `Position` incluindo saltos sobre adversário
- [ ] `CheckVictory` correto para ambos os jogadores
- [ ] Cobertura de testes ≥ 90% em todos os use cases
- [ ] `flutter analyze` — zero warnings
- [ ] Graphify atualizado: módulo `game/domain` com status `complete`

### Riscos
- BFS incorreto é o bug mais crítico do jogo (permite bloqueio total inválido)
  → testar com mínimo 20 casos: paredes em L, paredes em linha, casos de borda
- `GetValidPawnMoves` deve cobrir TODOS os casos do CLAUDE.md (salto direto,
  salto lateral esquerda, salto lateral direita, borda do tabuleiro)

### Impacto arquitetural
Esta é a task de maior risco técnico do projeto. A lógica de BFS e movimentos
válidos é o coração do jogo. Erros aqui afetam modo offline, casual e ranked.

---

## T08 — Feature: Game — Bot (IA Offline)

### Objetivo
Implementar o motor de IA para o modo offline com três dificuldades usando
Minimax com alpha-beta pruning. O bot deve rodar em Dart puro, sem rede.

### Arquivos afetados
```
CRIAR:
  lib/features/game/domain/services/bot_service.dart              ← interface
  lib/features/game/data/services/minimax_bot_service.dart        ← implementação
  lib/features/game/data/services/bot_strategies/
    easy_strategy.dart       ← movimento aleatório entre válidos
    medium_strategy.dart     ← minimax profundidade 2
    hard_strategy.dart       ← minimax profundidade 4 + heurística de caminho
```

### Estratégias por dificuldade
```
EASY:
  - Seleciona aleatoriamente entre movimentos válidos do peão
  - Nunca coloca paredes
  - Tempo de resposta: imediato

MEDIUM:
  - Minimax profundidade 2
  - Heurística: distância de Manhattan até linha de chegada
  - Coloca paredes apenas quando oponente está a ≤ 3 casas da vitória
  - Tempo de resposta: ≤ 100ms

HARD:
  - Minimax profundidade 4 + alpha-beta pruning
  - Heurística: diferença de distância BFS (caminho real, não Manhattan)
  - Coloca paredes estrategicamente para maximizar diferença de caminho
  - Tempo de resposta: ≤ 500ms (rodar em Isolate para não travar UI)
```

### Isolate para HARD
```dart
// Hard difficulty roda em Isolate separado para não travar o Flame loop
Future<GameAction> computeHardMove(GameStateEntity state) async {
  return await Isolate.run(() => HardStrategy().compute(state));
}
```

### Dependências
- T07 concluída (domain completo com ValidateWallPlacement e GetValidPawnMoves)

### Critérios de conclusão
- [ ] Easy nunca trava o jogo (movimentos sempre válidos)
- [ ] Medium responde em ≤ 100ms em device mid-range
- [ ] Hard responde em ≤ 500ms em Isolate (não trava UI)
- [ ] Hard vence Easy em ≥ 90% das partidas simuladas
- [ ] Testes: simular 100 partidas bot vs bot por nível, verificar que terminam
- [ ] `flutter analyze` — zero warnings
- [ ] Graphify atualizado: módulo `game/bot` com status `complete`

### Riscos
- Minimax sem profundidade limitada pode travar em estados complexos
  → limitar profundidade e testar com timer em cada nível
- Isolate tem overhead de inicialização — pré-aquecer no onLoad do GameScreen

### Impacto arquitetural
Bot roda inteiramente local. Não toca Supabase. Pode ser testado antes do
multiplayer estar pronto.

---

## T09 — Feature: Game — Data

### Objetivo
Implementar datasources (Supabase remote + Hive local), modelos DTO,
mappers e o repository impl da feature de jogo.

### Arquivos afetados
```
CRIAR:
  lib/features/game/data/models/game_state_model.dart
  lib/features/game/data/models/move_model.dart
  lib/features/game/data/models/wall_model.dart
  lib/features/game/data/mappers/game_mapper.dart
  lib/features/game/data/datasources/game_remote_datasource.dart
  lib/features/game/data/datasources/game_local_datasource.dart   ← Hive
  lib/features/game/data/repositories/game_repository_impl.dart
```

### GameRemoteDataSource — métodos
```dart
abstract class GameRemoteDataSource {
  Future<GameStateModel> createMatch(String mode, String player1Id, {String? botDifficulty});
  Future<GameStateModel> getMatch(String matchId);
  Future<void> submitMove(String matchId, String playerId, MoveModel move);
  Future<List<MoveModel>> getMovesFrom(String matchId, int fromMoveNumber);
  Stream<GameStateModel> watchMatch(String matchId);   // Supabase Realtime
  Future<void> resignMatch(String matchId, String playerId);
}
```

### Realtime — subscrição
```dart
Stream<GameStateModel> watchMatch(String matchId) {
  return _supabase
    .from('moves')
    .stream(primaryKey: ['id'])
    .eq('match_id', matchId)
    .order('move_number')
    .map((rows) => /* reconstrói estado a partir dos moves */);
}
```

### Hive boxes
```dart
// Abre no HiveConfig (T04)
Box<Map> activeGameBox        // 'active_game' → GameStateModel serializado
Box<List> matchHistoryBox     // 'match_history' → últimas 20 partidas
```

### Dependências
- T07 concluída (domain com entities e repository interface)
- T04 concluída (Supabase e Hive inicializados, schema existente)

### Critérios de conclusão
- [ ] Todos os DTOs com `@JsonSerializable` e testes de serialização
- [ ] Mappers cobrindo todos os campos (zero perda de dados na conversão)
- [ ] `GameRepositoryImpl` trata NetworkFailure, ServerFailure, CacheFailure
- [ ] Realtime stream funcional: mudança no banco reflete no stream em ≤ 300ms
- [ ] Cache Hive salva estado ao fechar app e restaura ao reabrir
- [ ] Testes unitários ≥ 80% de cobertura
- [ ] `flutter analyze` — zero warnings
- [ ] Graphify atualizado: módulo `game/data` com status `complete`

### Riscos
- Reconstrução de estado a partir de moves pode divergir do `board_state` no banco
  → sempre validar contra `board_state` JSONB como source of truth
- Realtime pode receber eventos fora de ordem → ordenar por `move_number` sempre

### Impacto arquitetural
Esta task conecta o domain ao Supabase. Erros de mapeamento aqui causam
estados de jogo corrompidos — testar exaustivamente os mappers.

---

## T10 — Feature: Game — Presentation (Providers + GameScreen)

### Objetivo
Implementar os providers Riverpod do jogo e a GameScreen que integra
o Flame widget com o estado reativo. Ainda sem os componentes visuais
finais — foco na integração de estado.

### Arquivos afetados
```
CRIAR:
  lib/features/game/presentation/providers/game_provider.dart
  lib/features/game/presentation/providers/game_notifier.dart
  lib/features/game/presentation/providers/timer_provider.dart
  lib/features/game/presentation/screens/game_screen.dart
  lib/features/game/presentation/game_components/quoridor_game.dart   ← FlameGame raiz
  lib/features/game/presentation/widgets/game_hud.dart                ← timer, paredes, turno
  lib/features/game/presentation/widgets/game_result_overlay.dart
```

### GameState
```dart
@freezed
class GameState with _$GameState {
  const factory GameState.initial() = _Initial;
  const factory GameState.loading() = _Loading;
  const factory GameState.active({
    required GameStateEntity game,
    required bool isMyTurn,
    required InteractionMode interactionMode,  // movePawn | placeWall
    Position? wallPreviewPosition,
    WallOrientation? wallPreviewOrientation,
    required List<Position> validMoves,        // highlights no tabuleiro
  }) = _Active;
  const factory GameState.finished({
    required String winnerId,
    required bool iWon,
    int? eloChange,                            // null em casual/offline
  }) = _Finished;
  const factory GameState.error(Failure failure) = _Error;
}
```

### GameScreen — estrutura
```dart
// GameScreen envolve o FlameGame em GameWidget
// HUD fica em Flutter (fora do Flame) — timer, contador de paredes, botão resignar
// Overlay de resultado em Flutter sobre o Flame
Stack(children: [
  GameWidget(game: QuoridorGame(ref: ref)),   // Flame
  GameHud(),                                  // Flutter HUD
  if (isFinished) GameResultOverlay(),        // Flutter overlay
])
```

### Dependências
- T07, T08, T09 concluídas

### Critérios de conclusão
- [ ] `GameNotifier` delega 100% das ações para use cases (zero lógica de negócio no notifier)
- [ ] `GameScreen` inicializa partida offline, casual ou ranked baseada no parâmetro de rota
- [ ] `QuoridorGame` (Flame) recebe estado via provider e re-renderiza corretamente
- [ ] HUD mostra: timer de cada jogador, paredes restantes, indicador de turno
- [ ] Tela de resultado exibe vencedor e variação de ELO (ranked)
- [ ] `flutter analyze` — zero warnings
- [ ] Graphify atualizado: módulo `game/presentation` com status `in_progress`

### Riscos
- Sincronização entre Flame loop (60fps) e Riverpod state pode causar rebuilds excessivos
  → usar `ref.listen` em vez de `ref.watch` dentro do FlameGame

---

## T11 — Feature: Game — Flame Components (Visual)

### Objetivo
Implementar todos os componentes visuais do Flame: tabuleiro estilizado,
peões com material PBR simulado, paredes coloridas por jogador,
preview de parede, partículas e animações.

### Arquivos afetados
```
CRIAR:
  lib/features/game/presentation/game_components/board_component.dart
  lib/features/game/presentation/game_components/cell_component.dart
  lib/features/game/presentation/game_components/pawn_component.dart
  lib/features/game/presentation/game_components/wall_component.dart
  lib/features/game/presentation/game_components/wall_preview_component.dart
  lib/features/game/presentation/game_components/valid_move_indicator.dart
  lib/features/game/presentation/game_components/particle_effects.dart
  assets/images/                              ← sprites de peão, tabuleiro, paredes
  assets/audio/                               ← sons de movimento e colocação de parede
```

### Especificações visuais (do CLAUDE.md)
```
TABULEIRO:
  - Fundo: AppColors.boardCell com grid sutil AppColors.boardLine
  - Cells: 56×56px com gap de 8px para slot de parede
  - Tamanho total: (56×9) + (8×8) = 504 + 64 = 568px

PEÕES:
  - Forma: elipse (simulando esfera vista de leve ângulo)
  - Tamanho: 40×46px
  - Player1: gradiente radial AppColors.player1Color (claro → escuro)
  - Player2: gradiente radial AppColors.player2Color
  - Sombra projetada: offset (2,4), blur 8, opacidade 40%
  - Animação de movimento: lerp 150ms, easing easeOutCubic

PAREDES:
  - Tamanho: 8×120px (vertical) ou 120×8px (horizontal)
  - Player1: AppColors.wallPlayer1 com emissive glow
  - Player2: AppColors.wallPlayer2 com emissive glow
  - Animação de colocação: scale 0→1, 120ms, easeOutBack
  - Partículas: 6 sparks na cor da parede, duração 400ms

PREVIEW:
  - Mesma forma da parede, opacidade 40%
  - Borda tracejada na cor do jogador
  - Vermelho se posição inválida
```

### Dependências
- T10 concluída (providers e GameScreen integrados)

### Critérios de conclusão
- [ ] 60fps constante em Pixel 6 e iPhone 12 (mid-range)
- [ ] Todos os componentes recebem dados via construtor — zero acesso a Supabase
- [ ] Input: tap em célula move peão; tap em slot de parede mostra preview; segundo tap confirma
- [ ] Feedback háptico: `HapticFeedback.lightImpact()` em movimento, médio em colocação de parede
- [ ] Sons: movimento e colocação de parede com volume controlável
- [ ] Preview vermelho para posições inválidas (parede fora do tabuleiro, sobreposição, bloqueio BFS)
- [ ] Animações não bloqueiam input
- [ ] Graphify atualizado: módulo `game/presentation` com status `complete`

### Riscos
- Gradientes e sombras em Flame podem impactar performance em devices antigos
  → ter versão simplificada (sem partículas) ativável por feature flag
- Tamanho do tabuleiro em telas pequenas (< 5") pode ficar apertado
  → calcular `kCellSize` dinamicamente baseado em `MediaQuery.size.shortestSide`

---

## T12 — Feature: Matchmaking

### Objetivo
Implementar fila de matchmaking para casual e ranked, criação e entrada
em salas privadas por código, e a Edge Function de pareamento no servidor.

### Arquivos afetados
```
CRIAR:
  lib/features/matchmaking/domain/entities/match_entity.dart
  lib/features/matchmaking/domain/repositories/matchmaking_repository.dart
  lib/features/matchmaking/domain/usecases/join_queue.dart
  lib/features/matchmaking/domain/usecases/leave_queue.dart
  lib/features/matchmaking/domain/usecases/create_private_room.dart
  lib/features/matchmaking/domain/usecases/join_private_room.dart
  lib/features/matchmaking/data/                                   ← datasource + impl
  lib/features/matchmaking/presentation/providers/matchmaking_provider.dart
  lib/features/matchmaking/presentation/screens/lobby_screen.dart
  lib/features/matchmaking/presentation/screens/waiting_screen.dart
  supabase/functions/matchmaking/index.ts
```

### Edge Function: matchmaking
```typescript
// Roda a cada 5s via cron OU disparada ao entrar na fila
// Lógica:
// 1. Buscar jogadores na fila com modo e ELO próximos (±200 ranked, qualquer casual)
// 2. Par encontrado → criar match → notificar ambos via Realtime
// 3. Par não encontrado → ampliar range de ELO ±50 por minuto na fila
```

### Dependências
- T06 concluída (currentUserProvider disponível)
- T09 concluída (game data para criar match)

### Critérios de conclusão
- [ ] Fila casual: qualquer jogador (anônimo ou registrado)
- [ ] Fila ranked: somente jogadores registrados (guard no use case)
- [ ] Sala privada: gera código de 6 caracteres, expira em 10 minutos
- [ ] WaitingScreen mostra: tempo na fila, botão de cancelar, animação de busca
- [ ] Realtime notifica ambos quando match é encontrado → navega para GameScreen
- [ ] Edge Function deployada e funcional no Supabase dev
- [ ] Testes: join + leave queue, criação e entrada em sala privada
- [ ] Graphify atualizado: módulo `matchmaking` com status `complete`

---

## T13 — Feature: Ranking

### Objetivo
Implementar tela de ranking global, perfil do jogador com histórico
de partidas, e a Edge Function de cálculo de ELO pós-partida.

### Arquivos afetados
```
CRIAR:
  lib/features/ranking/domain/entities/ranking_entry_entity.dart
  lib/features/ranking/domain/repositories/ranking_repository.dart
  lib/features/ranking/domain/usecases/get_leaderboard.dart
  lib/features/ranking/domain/usecases/get_player_profile.dart
  lib/features/ranking/domain/usecases/get_match_history.dart
  lib/features/ranking/data/                                       ← datasource + impl
  lib/features/ranking/presentation/providers/ranking_provider.dart
  lib/features/ranking/presentation/screens/ranking_screen.dart
  lib/features/ranking/presentation/screens/player_profile_screen.dart
  lib/features/ranking/presentation/widgets/ranking_entry_tile.dart
  supabase/functions/elo-update/index.ts
```

### ELO — fórmula
```typescript
// K-factor: 32 (iniciante <10 jogos), 24 (médio), 16 (avançado >50 jogos)
// expectedScore = 1 / (1 + 10^((eloOponente - eloJogador) / 400))
// novoElo = eloAtual + K * (resultado - expectedScore)
// resultado: 1 = vitória, 0 = derrota, 0.5 = empate (não existe no Quoridor)
// ELO mínimo: 100 (não vai abaixo)
```

### Dependências
- T06 concluída (auth)
- T09 concluída (game data)

### Critérios de conclusão
- [ ] Leaderboard com paginação (top 100, carrega mais ao scrollar)
- [ ] Ranking exibe apenas jogadores registrados (não-anônimos)
- [ ] Perfil exibe: ELO, wins/losses, win rate, últimas 20 partidas
- [ ] ELO atualizado pela Edge Function após cada partida ranked finalizada
- [ ] Anônimos veem o ranking mas não aparecem nele
- [ ] Graphify atualizado: módulo `ranking` com status `complete`

---

## T14 — Feature: Settings + Analytics + Feature Flags

### Objetivo
Implementar tela de configurações (som, haptic, tema), serviço de analytics,
repositório de feature flags e a tela de perfil com opção de upgrade de conta.

### Arquivos afetados
```
CRIAR:
  lib/features/settings/presentation/screens/settings_screen.dart
  lib/core/services/analytics_service.dart
  lib/core/services/feature_flag_service.dart
  lib/core/providers/analytics_provider.dart
  lib/core/providers/feature_flag_provider.dart
```

### Dependências
- T06 concluída (auth — para exibir opção de upgrade)

### Critérios de conclusão
- [ ] Settings: toggle de som, toggle de haptic, tema claro/escuro, opção de upgrade de conta
- [ ] `AnalyticsService.track()` funcional com todos os eventos do CLAUDE.md
- [ ] Feature flags cacheadas localmente com TTL de 5 minutos
- [ ] Eventos de analytics enviados em batch ao reconectar (se offline)
- [ ] Graphify atualizado: módulos `settings` e `core/services` com status `complete`

---

## T15 — Integração Final, Testes E2E e Preparação para Deploy

### Objetivo
Integrar todos os módulos, executar testes end-to-end nos fluxos críticos,
ajustar performance, configurar CI/CD e preparar builds de produção.

### Ações
```
1. Testes E2E com Patrol:
   - Fluxo completo: abrir app → jogar offline (easy) → terminar
   - Fluxo: jogar casual online → matchmaking → partida → resultado
   - Fluxo: upgrade de conta → jogar ranked → ver ranking
   - Fluxo: criar sala privada → convidar → jogar

2. Performance:
   - Profile em Pixel 6 e iPhone 12: garantir 60fps durante partida
   - Tempo de cold start < 2s
   - Tempo de matchmaking displayed < 200ms após match encontrado

3. CI/CD (GitHub Actions):
   - flutter analyze
   - flutter test --coverage (mínimo 80% geral)
   - build android appbundle
   - build ios ipa
   - supabase db push (staging)
   - supabase functions deploy (staging)

4. Environments:
   - .env.development
   - .env.staging
   - .env.production

5. Graphify — revisão final:
   - Todos os módulos com status `complete`
   - Todos os ADRs registrados
   - Fluxo de dados documentado para cada feature
```

### Critérios de conclusão
- [ ] Todos os 4 fluxos E2E passando
- [ ] 60fps em device mid-range durante partida ativa
- [ ] CI/CD pipeline verde no GitHub Actions
- [ ] Build de staging funcionando (Android + iOS)
- [ ] Zero erros no Sentry em staging após smoke test
- [ ] CLAUDE.md atualizado com qualquer decisão tomada durante implementação
- [ ] Graphify 100% atualizado e consistente com a codebase

---

## RESUMO DE DEPENDÊNCIAS

```
T01 (scaffold)
  └── T02 (tema/constantes/erros)
        └── T03 (roteamento/widgets)
              └── T04 (supabase/hive/bootstrap)
                    ├── T05 (auth domain+data)
                    │     └── T06 (auth presentation)
                    │           └── T12 (matchmaking)
                    │           └── T13 (ranking)
                    │           └── T14 (settings)
                    └── T07 (game domain)
                          ├── T08 (bot/IA)
                          └── T09 (game data)
                                └── T10 (game presentation/providers)
                                      └── T11 (flame components/visual)
                                            └── T15 (integração/deploy)
```

---

## MÉTRICAS DE QUALIDADE DA v1

| Métrica | Meta |
|---|---|
| Cobertura de testes (domain) | ≥ 90% |
| Cobertura de testes (data) | ≥ 80% |
| Cobertura de testes (geral) | ≥ 80% |
| FPS durante partida | 60fps constante |
| Cold start | < 2 segundos |
| Round-trip de movimento online | < 300ms |
| Crash-free rate | > 99.5% |
| `flutter analyze` warnings | 0 |