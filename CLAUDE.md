# CLAUDE.md — Fonte Principal de Verdade Arquitetural

> **Projeto:** Quoridor Mobile
> **Versão do documento:** 1.0.0
> **Stack:** Flutter · Flame · Dart · Riverpod · GoRouter · Supabase · PostgreSQL
> **Arquitetura:** Clean Architecture · Feature First · SOLID
> **Última atualização:** gerado na criação do projeto

---

## ÍNDICE

1. [Stack Completa](#1-stack-completa)
2. [Arquitetura Oficial](#2-arquitetura-oficial)
3. [Estrutura de Pastas](#3-estrutura-de-pastas)
4. [Separação Domain / Data / Presentation](#4-separação-domain--data--presentation)
5. [Padrões de Naming](#5-padrões-de-naming)
6. [Convenções de Código](#6-convenções-de-código)
7. [Padrões Obrigatórios de Implementação](#7-padrões-obrigatórios-de-implementação)
8. [Regras por Tipo de Artefato](#8-regras-por-tipo-de-artefato)
9. [Gerenciamento de Estado (Riverpod)](#9-gerenciamento-de-estado-riverpod)
10. [Sistema de Autenticação](#10-sistema-de-autenticação)
11. [Modelagem Inicial do Banco (PostgreSQL)](#11-modelagem-inicial-do-banco-postgresql)
12. [Estratégia Multiplayer](#12-estratégia-multiplayer)
13. [Sincronização em Tempo Real](#13-sincronização-em-tempo-real)
14. [Supabase — Uso e Regras](#14-supabase--uso-e-regras)
15. [Padrões Visuais e UI/UX](#15-padrões-visuais-e-uiux)
16. [Sistema de Analytics](#16-sistema-de-analytics)
17. [Feature Flags](#17-feature-flags)
18. [Monetização](#18-monetização)
19. [Internacionalização (i18n)](#19-internacionalização-i18n)
20. [Acessibilidade](#20-acessibilidade)
21. [Estratégia Offline](#21-estratégia-offline)
22. [Tratamento de Erros](#22-tratamento-de-erros)
23. [Sistema de Logs](#23-sistema-de-logs)
24. [Observabilidade](#24-observabilidade)
25. [Regras de Performance](#25-regras-de-performance)
26. [Regras de Segurança](#26-regras-de-segurança)
27. [Testes](#27-testes)
28. [CI/CD e Deploy](#28-cicd-e-deploy)
29. [Versionamento](#29-versionamento)
30. [Padrões de Commits](#30-padrões-de-commits)
31. [Organização de Features](#31-organização-de-features)
32. [Fluxo de Trabalho (Tasks)](#32-fluxo-de-trabalho-tasks)
33. [Graphify — Fonte de Verdade Estrutural](#33-graphify--fonte-de-verdade-estrutural)
34. [Documentação Obrigatória](#34-documentação-obrigatória)
35. [Escalabilidade](#35-escalabilidade)

---

## 1. STACK COMPLETA

### Core

| Camada | Tecnologia | Versão mínima | Justificativa |
|---|---|---|---|
| Framework UI | Flutter | 3.22+ | Cross-platform mobile, hot reload, widgets ricos |
| Linguagem | Dart | 3.4+ | Tipagem forte, null safety, async nativo |
| Game Engine | Flame | 1.18+ | Renderização do tabuleiro, animações, input touch |
| Estado | Riverpod | 2.5+ | Reatividade declarativa, testável, sem context |
| Navegação | GoRouter | 13+ | Roteamento declarativo, deep links, guards |
| Backend | Supabase | SDK 2.x | Auth + Postgres + Realtime + Storage + Edge Functions |
| Banco | PostgreSQL 15 | via Supabase | Relacional, Row Level Security, triggers |
| Realtime | Supabase Realtime | built-in | WebSocket gerenciado para sincronização de partida |
| Serverless | Supabase Edge Functions | Deno/TS | Lógica de matchmaking, ELO, validação server-side |

### Qualidade e Tooling

| Ferramenta | Uso |
|---|---|
| `flutter_lints` + `very_good_analysis` | Linting estrito |
| `build_runner` + `freezed` | Geração de código para entities/models |
| `json_serializable` | Serialização JSON tipada |
| `mocktail` | Mocks em testes unitários |
| `flutter_test` + `flame_test` | Testes unitários e de widget/game |
| `integration_test` | Testes end-to-end |
| `patrol` | Testes de integração avançados mobile |

### Observabilidade e Analytics

| Ferramenta | Uso |
|---|---|
| `sentry_flutter` | Crash reporting e performance tracing |
| `supabase` (custom events) | Analytics de produto via tabela `analytics_events` |
| `logger` | Logs estruturados em desenvolvimento |

### Utilitários

| Pacote | Uso |
|---|---|
| `freezed` | Imutabilidade + copyWith + pattern matching |
| `dartz` | Either/Option para tratamento funcional de erros |
| `get_it` (opcional) | Service locator para injeção fora do widget tree |
| `shared_preferences` | Persistência leve local (prefs, flags offline) |
| `hive_flutter` | Cache local estruturado (estado offline) |
| `connectivity_plus` | Detecção de estado de rede |
| `flutter_dotenv` | Variáveis de ambiente |

---

## 2. ARQUITETURA OFICIAL

### Princípio geral

O projeto segue **Clean Architecture** com organização **Feature First**. Cada feature é um módulo autônomo com suas próprias camadas `domain`, `data` e `presentation`. Nenhuma camada de nível superior conhece detalhes de camadas inferiores. Dependências apontam sempre para dentro (em direção ao domain).

```
┌─────────────────────────────────────────────┐
│              PRESENTATION                   │
│   Widgets · Screens · Game Components       │
│   Riverpod Providers · GoRouter             │
└────────────────────┬────────────────────────┘
                     │ usa
┌────────────────────▼────────────────────────┐
│                 DOMAIN                      │
│   Entities · Use Cases · Repository         │
│   Interfaces · Value Objects · Failures     │
└────────────────────┬────────────────────────┘
                     │ implementado por
┌────────────────────▼────────────────────────┐
│                  DATA                       │
│   Repository Impl · Data Sources            │
│   DTOs · Mappers · Supabase · Hive          │
└─────────────────────────────────────────────┘
```

### Fluxo de dados obrigatório

```
UI Event
  → Provider (Riverpod)
    → Use Case (domain)
      → Repository Interface (domain)
        → Repository Impl (data)
          → Data Source (Supabase / Local)
            → DTO → Entity (mapper)
              → volta como Either<Failure, Entity>
                → Provider atualiza estado
                  → UI reativa renderiza
```

Nenhuma etapa pode ser pulada. Nunca.

---

## 3. ESTRUTURA DE PASTAS

```
lib/
├── core/                          # Infraestrutura transversal
│   ├── config/
│   │   ├── app_config.dart        # Env vars, feature flags
│   │   ├── supabase_config.dart   # Inicialização Supabase
│   │   └── flame_config.dart      # Config global do Flame
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── game_constants.dart    # Tamanho tabuleiro, paredes, etc.
│   │   └── route_constants.dart
│   ├── errors/
│   │   ├── failures.dart          # Sealed classes de falha
│   │   └── exceptions.dart        # Exceções internas
│   ├── extensions/
│   ├── network/
│   │   └── network_info.dart      # Abstração de conectividade
│   ├── router/
│   │   ├── app_router.dart        # GoRouter central
│   │   └── route_guards.dart      # Auth guards
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   └── app_spacing.dart
│   ├── utils/
│   │   ├── elo_calculator.dart
│   │   └── pathfinding.dart       # BFS para validação anti-bloqueio
│   └── widgets/                   # Widgets reutilizáveis globais
│       ├── app_button.dart
│       ├── app_loading.dart
│       └── app_error_view.dart
│
├── features/
│   ├── auth/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart        # interface
│   │   │   └── usecases/
│   │   │       ├── sign_in_with_google.dart
│   │   │       ├── sign_in_anonymous.dart
│   │   │       ├── sign_out.dart
│   │   │       └── get_current_user.dart
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── auth_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   └── user_model.dart             # DTO
│   │   │   ├── mappers/
│   │   │   │   └── user_mapper.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── auth_provider.dart
│   │       ├── screens/
│   │       │   ├── login_screen.dart
│   │       │   └── profile_screen.dart
│   │       └── widgets/
│   │           └── google_sign_in_button.dart
│   │
│   ├── game/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── board_entity.dart
│   │   │   │   ├── pawn_entity.dart
│   │   │   │   ├── wall_entity.dart
│   │   │   │   └── game_state_entity.dart
│   │   │   ├── value_objects/
│   │   │   │   ├── position.dart              # (col, row) imutável
│   │   │   │   ├── wall_placement.dart        # (pos, orientation)
│   │   │   │   └── player_color.dart
│   │   │   ├── repositories/
│   │   │   │   └── game_repository.dart       # interface
│   │   │   └── usecases/
│   │   │       ├── move_pawn.dart
│   │   │       ├── place_wall.dart
│   │   │       ├── validate_wall_placement.dart
│   │   │       ├── check_victory.dart
│   │   │       └── get_valid_moves.dart
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── game_remote_datasource.dart   # Supabase
│   │   │   │   └── game_local_datasource.dart    # Hive
│   │   │   ├── models/
│   │   │   │   ├── game_state_model.dart
│   │   │   │   ├── move_model.dart
│   │   │   │   └── wall_model.dart
│   │   │   ├── mappers/
│   │   │   │   └── game_mapper.dart
│   │   │   └── repositories/
│   │   │       └── game_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   ├── game_provider.dart
│   │       │   ├── board_provider.dart
│   │       │   └── timer_provider.dart
│   │       ├── screens/
│   │       │   └── game_screen.dart
│   │       └── game_components/               # Flame components
│   │           ├── quoridor_game.dart         # FlameGame root
│   │           ├── board_component.dart
│   │           ├── pawn_component.dart
│   │           ├── wall_component.dart
│   │           ├── wall_preview_component.dart
│   │           └── cell_component.dart
│   │
│   ├── matchmaking/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── match_entity.dart
│   │   │   │   └── queue_entry_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── matchmaking_repository.dart
│   │   │   └── usecases/
│   │   │       ├── join_queue.dart
│   │   │       ├── leave_queue.dart
│   │   │       └── create_private_room.dart
│   │   ├── data/
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── matchmaking_provider.dart
│   │       └── screens/
│   │           ├── lobby_screen.dart
│   │           └── waiting_screen.dart
│   │
│   ├── ranking/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── ranking_entry_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── ranking_repository.dart
│   │   │   └── usecases/
│   │   │       └── get_leaderboard.dart
│   │   ├── data/
│   │   └── presentation/
│   │       ├── providers/
│   │       └── screens/
│   │           └── ranking_screen.dart
│   │
│   └── settings/
│       ├── domain/
│       ├── data/
│       └── presentation/
│
├── l10n/                          # Internacionalização
│   ├── app_en.arb
│   └── app_pt.arb
│
└── main.dart                      # Entry point
    bootstrap.dart                 # Inicialização de serviços

supabase/
├── migrations/                    # SQL migrations versionadas
│   ├── 001_initial_schema.sql
│   ├── 002_rls_policies.sql
│   └── 003_realtime_config.sql
├── functions/                     # Edge Functions (Deno/TypeScript)
│   ├── matchmaking/
│   │   └── index.ts
│   ├── elo-update/
│   │   └── index.ts
│   └── validate-move/
│       └── index.ts
└── seed.sql

test/
├── unit/
│   ├── features/
│   │   ├── game/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   └── auth/
│   └── core/
├── widget/
├── integration/
└── helpers/
    ├── fakes/
    └── fixtures/
```

---

## 4. SEPARAÇÃO DOMAIN / DATA / PRESENTATION

### Domain — regras puras, zero dependências externas

- Contém: `Entity`, `ValueObject`, `UseCase`, `Repository` (interface), `Failure`
- **Proibido importar:** Flutter, Supabase, Hive, qualquer pacote de infra
- **Único import permitido:** `dartz` (Either/Option) e `freezed`
- Entities são imutáveis (`@freezed`)
- Use Cases retornam `Future<Either<Failure, T>>`
- Repository interfaces definem contratos — nunca implementações

```dart
// CORRETO — domain/usecases/place_wall.dart
class PlaceWall {
  final GameRepository _repository;
  const PlaceWall(this._repository);

  Future<Either<Failure, GameStateEntity>> call(PlaceWallParams params) async {
    final isValid = _validateWallPlacement(params);
    if (!isValid) return Left(InvalidWallPlacementFailure());
    return _repository.placeWall(params);
  }
}
```

### Data — implementações de infra

- Contém: `RepositoryImpl`, `RemoteDataSource`, `LocalDataSource`, `Model` (DTO), `Mapper`
- Models são a representação JSON/DB — sempre diferentes das Entities
- Mappers convertem `Model → Entity` e `Entity → Model`
- DataSources são a única camada que toca Supabase ou Hive
- RepositoryImpl coordena remote + local, trata exceções e converte em Failures

```dart
// CORRETO — data/repositories/game_repository_impl.dart
class GameRepositoryImpl implements GameRepository {
  final GameRemoteDataSource _remote;
  final GameLocalDataSource _local;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, GameStateEntity>> placeWall(PlaceWallParams p) async {
    try {
      if (await _network.isConnected) {
        final model = await _remote.placeWall(p);
        final entity = GameMapper.toEntity(model);
        await _local.cacheGameState(model);
        return Right(entity);
      } else {
        return Left(NetworkFailure());
      }
    } on SupabaseException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
```

### Presentation — UI e estado reativo

- Contém: `Screen`, `Widget`, `Provider` (Riverpod), `FlameComponent`
- Providers chamam Use Cases — nunca Repositories diretamente
- Screens são burras: apenas leem estado e disparam eventos
- Lógica de negócio zero em widgets
- FlameComponents são renderização pura — estado vem de providers via `ref`

---

## 5. PADRÕES DE NAMING

### Arquivos

```
snake_case para todos os arquivos .dart
Sufixo obrigatório por tipo:

_entity.dart         → Entity (domain)
_model.dart          → DTO/Model (data)
_mapper.dart         → Mapper (data)
_repository.dart     → Interface (domain)
_repository_impl.dart → Implementação (data)
_datasource.dart     → DataSource (data)
_usecase.dart        → (não usa sufixo — o nome é o verbo: place_wall.dart)
_provider.dart       → Riverpod Provider (presentation)
_screen.dart         → Tela completa (presentation)
_widget.dart         → Widget reutilizável
_component.dart      → Flame Component
_notifier.dart       → StateNotifier/Notifier (Riverpod)
_state.dart          → Estado de um Notifier
```

### Classes

```dart
// Entities
class GameStateEntity { }
class WallEntity { }

// Models (DTOs)
class GameStateModel { }

// Use Cases — verbo no infinitivo
class PlaceWall { }
class MovePawn { }
class GetLeaderboard { }

// Repositories
abstract class GameRepository { }
class GameRepositoryImpl implements GameRepository { }

// Providers (variáveis, camelCase)
final gameStateProvider = StateNotifierProvider<GameNotifier, GameState>(...);
final currentUserProvider = StreamProvider<UserEntity?>(...);

// Notifiers
class GameNotifier extends StateNotifier<GameState> { }

// Failures (sealed)
sealed class Failure { }
class NetworkFailure extends Failure { }
class ServerFailure extends Failure { }
class InvalidWallPlacementFailure extends Failure { }
```

### Variáveis e funções

```dart
// camelCase para variáveis e funções
final boardSize = 9;
void handleWallPlacement(WallPlacement placement) { }

// SCREAMING_SNAKE_CASE para constantes globais
const int BOARD_SIZE = 9;
const int WALLS_PER_PLAYER = 10;

// Prefixo _ para privado
final _supabaseClient = Supabase.instance.client;
```

---

## 6. CONVENÇÕES DE CÓDIGO

### Dart / Flutter

- Null safety obrigatório — zero `!` sem comentário justificando
- `late` proibido exceto em inicializações garantidas de ciclo de vida Flame
- Sempre usar `const` onde possível
- `@immutable` em todas as Entities e Value Objects
- Máximo de 80 caracteres por linha
- Máximo de 300 linhas por arquivo — se passar, refatorar
- Máximo de 20 linhas por função — se passar, extrair
- Toda função pública deve ter docstring `///`
- Proibido `dynamic` — sempre tipar explicitamente
- Proibido `var` fora de contextos locais óbvios
- Imports organizados: dart → flutter → packages → features → core

### Flame

- Toda lógica de jogo (movimentos válidos, vitória) fica no domain, nunca no component
- Components apenas recebem dados e renderizam
- Input handling no component → dispara evento → provider → use case
- Nunca acessar Supabase dentro de um FlameComponent

---

## 7. PADRÕES OBRIGATÓRIOS DE IMPLEMENTAÇÃO

```
❌ NUNCA fazer                          ✅ SEMPRE fazer
──────────────────────────────────────────────────────────────────
Acessar Supabase na UI                  Acessar via DataSource → Repository → UseCase
Regra de negócio em Widget              Regra de negócio em UseCase
Lógica multiplayer no Flame component  Lógica multiplayer em providers/usecases
Misturar camadas                        Respeitar domain → data → presentation
Estado global sem justificativa         Usar providers escopados à feature
Dependências circulares                 Injeção unidirecional via construtor
Adicionar lib sem justificar            Documentar necessidade em ADR
Código temporário/hack                  Solução definitiva ou TODO rastreável
Arquivos duplicados                     Reutilizar via core/ ou feature compartilhada
Exceção silenciosa                      Capturar, logar e retornar Failure
```

---

## 8. REGRAS POR TIPO DE ARTEFATO

### Entity

- `@freezed` obrigatório
- Sem métodos de negócio complexos (só helpers de apresentação simples)
- Sem referência a DTOs, Supabase ou Flutter
- Sempre imutável

```dart
@freezed
class WallEntity with _$WallEntity {
  const factory WallEntity({
    required Position position,
    required WallOrientation orientation,
    required String ownerId,
  }) = _WallEntity;
}
```

### Value Object

- `@freezed` com validação no factory
- Retorna `Either<Failure, ValueObject>` quando inválido

```dart
@freezed
class Position with _$Position {
  const Position._();

  const factory Position({
    required int col,  // 0–8
    required int row,  // 0–8
  }) = _Position;

  static Either<Failure, Position> create(int col, int row) {
    if (col < 0 || col > 8 || row < 0 || row > 8) {
      return Left(InvalidPositionFailure());
    }
    return Right(Position(col: col, row: row));
  }

  bool get isValid => col >= 0 && col <= 8 && row >= 0 && row <= 8;
}
```

### Use Case

- Uma classe = uma ação
- Sempre `call()` como método principal
- Sempre retorna `Future<Either<Failure, T>>`
- Recebe `Params` como objeto tipado (nunca parâmetros soltos)
- Não instancia dependências — recebe via construtor

```dart
class PlaceWall {
  final GameRepository _repository;
  final ValidateWallPlacement _validate;

  const PlaceWall(this._repository, this._validate);

  Future<Either<Failure, GameStateEntity>> call(PlaceWallParams p) async {
    final validation = await _validate(p);
    return validation.fold(
      (failure) => Left(failure),
      (_) => _repository.placeWall(p),
    );
  }
}

class PlaceWallParams {
  final String gameId;
  final WallPlacement placement;
  const PlaceWallParams({required this.gameId, required this.placement});
}
```

### Repository Interface

- Só assinaturas, zero implementação
- Retornos sempre `Future<Either<Failure, T>>` ou `Stream<Either<Failure, T>>`

### DataSource

- Remote: só chama Supabase — sem lógica de negócio
- Local: só lê/escreve Hive — sem lógica de negócio
- Lança exceções (não retorna Either — quem converte é o RepositoryImpl)

### Provider (Riverpod)

- `ref.watch` para leitura reativa
- `ref.read` apenas em callbacks (onTap, etc.)
- Providers de feature ficam no arquivo `_provider.dart` da feature
- Providers de infra ficam em `core/providers/`
- Sempre usar `autoDispose` exceto em providers globais justificados

```dart
// presentation/providers/game_provider.dart
final gameNotifierProvider =
    StateNotifierProvider.autoDispose<GameNotifier, GameState>(
  (ref) => GameNotifier(
    placeWall: ref.watch(placeWallProvider),
    movePawn: ref.watch(movePawnProvider),
  ),
);
```

### Widget

- Zero lógica de negócio
- Zero chamadas diretas a Supabase
- Props tipadas, sem `dynamic`
- `const` quando sem estado interno
- Máximo de 150 linhas — extrair sub-widgets se necessário

### FlameComponent

- Herda de `PositionComponent`, `SpriteComponent`, ou equivalente
- Recebe dados via construtor ou via `onMount` lendo provider
- Input → dispara `GameEvent` → provider processa
- Sem `Future` de infra dentro do component

---

## 9. GERENCIAMENTO DE ESTADO (RIVERPOD)

### Hierarquia de providers

```
Infra providers (core)
  └── supabaseClientProvider
  └── networkInfoProvider

Feature providers
  └── authProvider → usa supabaseClientProvider
  └── gameNotifierProvider → usa PlaceWall, MovePawn (use cases)
  └── matchmakingProvider → usa JoinQueue, LeaveQueue
  └── rankingProvider → usa GetLeaderboard
```

### Estados de jogo

```dart
@freezed
class GameState with _$GameState {
  const factory GameState.initial() = _Initial;
  const factory GameState.loading() = _Loading;
  const factory GameState.active({
    required GameStateEntity game,
    required bool isMyTurn,
    required int myWallsLeft,
    required int opponentWallsLeft,
  }) = _Active;
  const factory GameState.finished({
    required String winnerId,
    required int eloChange,
  }) = _Finished;
  const factory GameState.error(Failure failure) = _Error;
}
```

### Regras

- Estado nunca é mutado diretamente — sempre via `state = state.copyWith(...)`
- Notifiers não guardam lógica de negócio — delegam a use cases
- Stream do Supabase Realtime → alimenta provider via `StreamProvider`
- Providers de UI usam `select()` para evitar rebuilds desnecessários

---

## 10. SISTEMA DE AUTENTICAÇÃO

### Fluxo

```
App Launch
  → SupabaseAuth.onAuthStateChange (StreamProvider)
    → Autenticado → redireciona para /home
    → Não autenticado → redireciona para /login

Login options:
  1. Google Sign-In (OAuth via Supabase)
  2. Apple Sign-In (iOS obrigatório para App Store)
  3. Anônimo (jogada rápida, sem ranking)
```

### Regras

- Token JWT gerenciado pelo Supabase SDK — nunca armazenar manualmente
- Refresh automático via SDK
- `userId` (UUID) é a chave primária de tudo
- Anônimo pode jogar offline e partidas privadas
- Conversão de anônimo → conta real preserva histórico via `link_anonymous_user`

### Guard de rota (GoRouter)

```dart
redirect: (context, state) {
  final isAuthenticated = ref.read(authProvider).valueOrNull != null;
  final isAuthRoute = state.matchedLocation == '/login';

  if (!isAuthenticated && !isAuthRoute) return '/login';
  if (isAuthenticated && isAuthRoute) return '/home';
  return null;
}
```

---

## 11. MODELAGEM INICIAL DO BANCO (POSTGRESQL)

### Tabelas

```sql
-- Perfis de usuário (espelha auth.users)
CREATE TABLE profiles (
  id          UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username    TEXT UNIQUE NOT NULL,
  avatar_url  TEXT,
  elo         INTEGER NOT NULL DEFAULT 1000,
  wins        INTEGER NOT NULL DEFAULT 0,
  losses      INTEGER NOT NULL DEFAULT 0,
  is_anonymous BOOLEAN NOT NULL DEFAULT false,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Partidas
CREATE TABLE matches (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  player1_id      UUID NOT NULL REFERENCES profiles(id),
  player2_id      UUID REFERENCES profiles(id),         -- NULL enquanto aguarda
  status          TEXT NOT NULL DEFAULT 'waiting'
                  CHECK (status IN ('waiting','active','finished','abandoned')),
  mode            TEXT NOT NULL DEFAULT 'ranked'
                  CHECK (mode IN ('ranked','casual','private')),
  room_code       TEXT UNIQUE,                           -- partidas privadas
  winner_id       UUID REFERENCES profiles(id),
  board_state     JSONB NOT NULL DEFAULT '{}',           -- snapshot completo
  current_turn    UUID REFERENCES profiles(id),
  time_control_s  INTEGER NOT NULL DEFAULT 300,          -- segundos por jogador
  p1_time_left_ms INTEGER NOT NULL DEFAULT 300000,
  p2_time_left_ms INTEGER NOT NULL DEFAULT 300000,
  started_at      TIMESTAMPTZ,
  finished_at     TIMESTAMPTZ,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Movimentos (log auditável)
CREATE TABLE moves (
  id          BIGSERIAL PRIMARY KEY,
  match_id    UUID NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  player_id   UUID NOT NULL REFERENCES profiles(id),
  move_number INTEGER NOT NULL,
  move_type   TEXT NOT NULL CHECK (move_type IN ('pawn','wall')),
  payload     JSONB NOT NULL,
  -- payload pawn:  { "to": { "col": 4, "row": 3 } }
  -- payload wall:  { "pos": { "col": 4, "row": 3 }, "orientation": "h" }
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(match_id, move_number)
);

-- Fila de matchmaking
CREATE TABLE matchmaking_queue (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  player_id   UUID NOT NULL UNIQUE REFERENCES profiles(id),
  elo         INTEGER NOT NULL,
  joined_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Eventos de analytics
CREATE TABLE analytics_events (
  id          BIGSERIAL PRIMARY KEY,
  user_id     UUID REFERENCES profiles(id),
  event_name  TEXT NOT NULL,
  properties  JSONB DEFAULT '{}',
  session_id  TEXT,
  platform    TEXT,
  app_version TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Feature flags
CREATE TABLE feature_flags (
  key         TEXT PRIMARY KEY,
  enabled     BOOLEAN NOT NULL DEFAULT false,
  rollout_pct INTEGER NOT NULL DEFAULT 0 CHECK (rollout_pct BETWEEN 0 AND 100),
  description TEXT,
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

### Row Level Security (RLS)

```sql
-- profiles: usuário vê/edita só o próprio
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "profiles_select_own" ON profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "profiles_update_own" ON profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "profiles_select_public" ON profiles FOR SELECT USING (true); -- leitura pública para ranking

-- matches: participantes veem a própria partida
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;
CREATE POLICY "matches_participants" ON matches FOR ALL
  USING (auth.uid() IN (player1_id, player2_id));

-- moves: participantes veem os movimentos da partida
ALTER TABLE moves ENABLE ROW LEVEL SECURITY;
CREATE POLICY "moves_via_match" ON moves FOR SELECT
  USING (
    match_id IN (
      SELECT id FROM matches
      WHERE auth.uid() IN (player1_id, player2_id)
    )
  );

-- moves: só o dono do turno insere
CREATE POLICY "moves_insert_own_turn" ON moves FOR INSERT
  WITH CHECK (
    player_id = auth.uid() AND
    match_id IN (
      SELECT id FROM matches WHERE current_turn = auth.uid()
    )
  );

-- analytics: usuário só insere os próprios eventos
ALTER TABLE analytics_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY "analytics_insert_own" ON analytics_events FOR INSERT
  WITH CHECK (auth.uid() = user_id OR user_id IS NULL);

-- feature_flags: leitura pública, escrita restrita (service role)
ALTER TABLE feature_flags ENABLE ROW LEVEL SECURITY;
CREATE POLICY "flags_select_all" ON feature_flags FOR SELECT USING (true);
```

### Indexes

```sql
CREATE INDEX idx_moves_match_id ON moves(match_id);
CREATE INDEX idx_moves_match_number ON moves(match_id, move_number);
CREATE INDEX idx_matches_status ON matches(status);
CREATE INDEX idx_queue_elo ON matchmaking_queue(elo);
CREATE INDEX idx_profiles_elo ON profiles(elo DESC);
CREATE INDEX idx_analytics_user ON analytics_events(user_id, created_at);
```

---

## 12. ESTRATÉGIA MULTIPLAYER

### Modelo: Autoridade Distribuída com Validação Server-Side

O client envia a ação. O servidor (Edge Function) valida, persiste e notifica. O client NÃO aplica a ação antes da confirmação do servidor.

```
Client (Jogador A)
  → toca tela: quer colocar parede em e4h
  → provider chama UseCase
    → UseCase valida localmente (rápido, otimista)
      → chama Edge Function validate-move via Supabase
        → Edge Function valida BFS (anti-bloqueio)
          → INSERT em moves
          → UPDATE em matches.board_state
          → Supabase Realtime publica evento no canal da partida
            → Client A recebe confirmação → atualiza estado
            → Client B recebe o evento → atualiza estado
```

### Canal Realtime por partida

```dart
// Cada partida tem seu próprio canal
final channel = supabase.channel('match:$matchId')
  ..onPostgresChanges(
    event: PostgresChangeEvent.insert,
    schema: 'public',
    table: 'moves',
    filter: PostgresChangeFilter(
      type: FilterType.eq,
      column: 'match_id',
      value: matchId,
    ),
    callback: (payload) => _onNewMove(payload),
  )
  ..subscribe();
```

### Controle de turno

- `matches.current_turn` (UUID) define quem pode agir
- RLS em `moves` rejeita INSERT se não for o turno do jogador
- Timer gerenciado por Edge Function via cron (Supabase Scheduled Functions)

### Reconexão

```dart
// Ao reconectar, buscar estado atual do servidor
// e reprocessar movimentos perdidos por número de sequência
Future<void> _onReconnect() async {
  final lastKnownMove = state.lastMoveNumber;
  final missedMoves = await _repository.getMovesFrom(matchId, lastKnownMove);
  for (final move in missedMoves) {
    _applyMove(move);
  }
}
```

### Abandono de partida

- Se jogador desconectar > 60s: Edge Function marca partida como `abandoned`
- Oponente recebe vitória por W/O
- ELO ajustado proporcionalmente

---

## 13. SINCRONIZAÇÃO EM TEMPO REAL

### Habilitação no Supabase

```sql
-- Habilitar Realtime nas tabelas necessárias
ALTER PUBLICATION supabase_realtime ADD TABLE moves;
ALTER PUBLICATION supabase_realtime ADD TABLE matches;
```

### Canais e eventos

| Canal | Evento | Propósito |
|---|---|---|
| `match:{id}` | INSERT em `moves` | Novo movimento do adversário |
| `match:{id}` | UPDATE em `matches` | Mudança de status, timer, turno |
| `queue:{userId}` | UPDATE em `matchmaking_queue` | Match encontrado |

### Presença (online status)

```dart
// Presença no canal para detectar desconexão
channel.track({ 'user_id': userId, 'online_at': DateTime.now().toIso8601String() });
channel.onPresenceLeave((payload) => _handleOpponentDisconnect());
```

---

## 14. SUPABASE — USO E REGRAS

### Regras de acesso

- `supabaseClientProvider` é o único provider que expõe o client
- DataSources recebem o client via injeção — nunca `Supabase.instance.client` direto no domain/presentation
- Edge Functions são chamadas para operações que requerem autoridade de servidor (validação de BFS, cálculo de ELO)
- Nunca expor `service_role` key no client — apenas `anon` key

### Edge Functions

```
supabase/functions/
├── matchmaking/        → encontra par na fila, cria match
├── validate-move/      → valida movimento (BFS incluso), persiste
├── elo-update/         → calcula e atualiza ELO após partida
└── cleanup-abandoned/  → cron: limpa partidas abandonadas
```

### Storage

- Avatares: bucket `avatars` (público, RLS por userId)
- Assets de jogo (skins, etc.): bucket `game-assets` (público, read-only)

---

## 15. PADRÕES VISUAIS E UI/UX

### Design System

```dart
// core/theme/app_colors.dart
class AppColors {
  static const background     = Color(0xFF0F0F14);
  static const surface        = Color(0xFF1A1A24);
  static const primary        = Color(0xFF6C63FF);
  static const secondary      = Color(0xFFFF6584);
  static const player1Color   = Color(0xFF4FC3F7);  // azul frio
  static const player2Color   = Color(0xFFFF8A65);  // laranja
  static const wallPlayer1    = Color(0xFF4FC3F7);
  static const wallPlayer2    = Color(0xFFFF8A65);
  static const boardCell      = Color(0xFF1E1E2E);
  static const boardLine      = Color(0xFF2A2A3E);
  static const textPrimary    = Color(0xFFF0F0F5);
  static const textSecondary  = Color(0xFF9090A0);
  static const success        = Color(0xFF4CAF50);
  static const error          = Color(0xFFEF5350);
}
```

### Tabuleiro (Flame)

- Fundo: `boardCell` com grid sutil `boardLine`
- Peões: cilindros com gradiente + sombra projetada + brilho no topo
- Paredes: blocos semitransparentes com `emissive` na cor do dono + borda iluminada
- Animação de movimento: `lerp` suave 150ms com easing `easeOutCubic`
- Animação de colocação de parede: `scale` de 0 → 1 com partículas de brilho
- Preview de parede (hover): parede fantasma semitransparente antes de confirmar

### Tipografia

```dart
// Google Fonts: "Space Grotesk" (headings) + "Inter" (body)
static const heading1 = TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 28, fontWeight: FontWeight.w700);
static const heading2 = TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 22, fontWeight: FontWeight.w600);
static const body     = TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w400);
static const label    = TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w500);
static const mono     = TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13);
```

### Spacing

```dart
class AppSpacing {
  static const xs  = 4.0;
  static const sm  = 8.0;
  static const md  = 16.0;
  static const lg  = 24.0;
  static const xl  = 32.0;
  static const xxl = 48.0;
}
```

### Guidelines de UX

- Touch targets mínimo de 48×48dp em toda ação interativa
- Feedback háptico leve em colocação de parede (HapticFeedback.lightImpact)
- Feedback háptico médio em captura/vitória
- Loading states para toda operação assíncrona > 200ms
- Empty states ilustrados — nunca tela em branco
- Animações de transição de rota: fade + slide 250ms
- Sem janelas modais desnecessárias durante partida ativa
- Timer visível e pulsante nos últimos 10 segundos

---

## 16. SISTEMA DE ANALYTICS

### Eventos obrigatórios

```dart
// Todos os eventos passam pelo AnalyticsService
// que persiste em analytics_events via Supabase

enum AnalyticsEvent {
  appOpen,
  loginStarted,
  loginCompleted,
  loginFailed,
  matchStarted,
  matchFinished,
  moveMade,       // type: pawn | wall
  wallsExhausted,
  matchAbandoned,
  rankingViewed,
  settingsChanged,
  purchaseStarted,
  purchaseCompleted,
}
```

### AnalyticsService

```dart
// core/services/analytics_service.dart
class AnalyticsService {
  Future<void> track(
    AnalyticsEvent event, {
    Map<String, dynamic> properties = const {},
  }) async { ... }
}
```

- Nunca logar dados pessoais identificáveis (email, nome completo) nos eventos
- `user_id` é suficiente como referência
- Batch de eventos offline — enviar quando reconectar

---

## 17. FEATURE FLAGS

### Uso

```dart
// Lido de feature_flags no Supabase (cacheado local)
final featureFlagsProvider = FutureProvider<Map<String, bool>>((ref) async {
  return ref.watch(featureFlagRepositoryProvider).getAllFlags();
});

// Consumo na UI
final flags = ref.watch(featureFlagsProvider).valueOrNull ?? {};
if (flags['tournament_mode'] == true) {
  // mostrar botão de torneio
}
```

### Flags iniciais

| Flag | Default | Propósito |
|---|---|---|
| `ranked_matchmaking` | true | Liga/desliga matchmaking ranqueado |
| `tournament_mode` | false | Feature futura de torneios |
| `skins_store` | false | Loja de skins |
| `spectator_mode` | false | Modo espectador |
| `ai_opponent` | true | Bot offline |

---

## 18. MONETIZAÇÃO

### Modelo: Free-to-Play com Cosméticos

- **Gratuito sempre:** todo o gameplay — sem pay-to-win
- **Monetizável:** skins de peões, temas de tabuleiro, efeitos de parede
- **Implementação:** Supabase Storage para assets + `in_app_purchases` Flutter package
- **Tabela:** `user_purchases (user_id, item_id, purchased_at, platform, transaction_id)`
- RLS: usuário vê só as próprias compras
- Validação de compra: Edge Function valida recibo Apple/Google antes de liberar item

---

## 19. INTERNACIONALIZAÇÃO (i18n)

### Setup

- Package: `flutter_localizations` + `intl`
- Arquivos `.arb` em `lib/l10n/`
- Idiomas iniciais: `pt` (padrão) e `en`
- Nunca hardcodar string visível ao usuário — sempre via `AppLocalizations.of(context)`

```
// lib/l10n/app_pt.arb
{
  "appTitle": "Quoridor",
  "loginButton": "Entrar",
  "myTurn": "Sua vez",
  "opponentTurn": "Vez do adversário",
  "wallsLeft": "{count} paredes restantes",
  "@wallsLeft": { "placeholders": { "count": { "type": "int" } } }
}
```

---

## 20. ACESSIBILIDADE

- `Semantics` obrigatório em todos os elementos interativos do jogo
- Contraste mínimo WCAG AA (4.5:1) em texto sobre fundo
- Suporte a `textScaleFactor` — layouts não quebram com fontes grandes
- `excludeSemantics: true` em elementos puramente decorativos
- Descrição semântica das células do tabuleiro: `"Coluna E, Linha 4, vazia"`
- Suporte a VoiceOver (iOS) e TalkBack (Android) na navegação principal

---

## 21. ESTRATÉGIA OFFLINE

### O que funciona offline

- Partida contra IA (bot local com Minimax)
- Visualização do histórico de partidas cacheado
- Configurações e preferências

### O que requer online

- Matchmaking
- Partidas ranqueadas
- Ranking global
- Autenticação (exceto anônimo já logado)

### Cache local (Hive)

```dart
// Boxes Hive
HiveBox<GameStateModel>('active_game')   // partida em andamento
HiveBox<List<MatchModel>>('match_history') // últimas 20 partidas
HiveBox<ProfileModel>('my_profile')     // perfil local
HiveBox<Map>('feature_flags_cache')     // flags cacheadas
```

### Sync ao reconectar

```dart
// ConnectivityService monitora mudanças
// Ao ficar online: sincroniza eventos de analytics pendentes,
// verifica se partida ativa ainda existe no servidor
```

---

## 22. TRATAMENTO DE ERROS

### Hierarquia de Failures

```dart
// core/errors/failures.dart
sealed class Failure {
  final String message;
  const Failure(this.message);
}

// Rede
class NetworkFailure extends Failure { const NetworkFailure() : super('Sem conexão com a internet'); }
class TimeoutFailure extends Failure { const TimeoutFailure() : super('Tempo de requisição esgotado'); }

// Servidor
class ServerFailure extends Failure { const ServerFailure(super.message); }
class UnauthorizedFailure extends Failure { const UnauthorizedFailure() : super('Não autorizado'); }

// Jogo
class InvalidMovementFailure extends Failure { const InvalidMovementFailure() : super('Movimento inválido'); }
class InvalidWallPlacementFailure extends Failure { const InvalidWallPlacementFailure() : super('Posição de parede inválida'); }
class NotYourTurnFailure extends Failure { const NotYourTurnFailure() : super('Não é sua vez'); }
class NoWallsLeftFailure extends Failure { const NoWallsLeftFailure() : super('Sem paredes restantes'); }

// Cache
class CacheFailure extends Failure { const CacheFailure(super.message); }
```

### Tratamento na UI

```dart
// Sempre usar pattern matching em Either
ref.watch(gameProvider).when(
  data: (state) => state.map(
    initial: (_) => const GameInitialView(),
    loading: (_) => const AppLoading(),
    active: (s) => GameBoardView(state: s),
    finished: (s) => GameFinishedView(state: s),
    error: (s) => AppErrorView(failure: s.failure, onRetry: ...),
  ),
  loading: () => const AppLoading(),
  error: (e, _) => AppErrorView.unknown(),
);
```

---

## 23. SISTEMA DE LOGS

### Níveis

```dart
// core/services/logger_service.dart
// Usa package:logger internamente

class AppLogger {
  static void debug(String message, {Object? extra}) { ... }
  static void info(String message, {Object? extra}) { ... }
  static void warning(String message, {Object? extra}) { ... }
  static void error(String message, {Object? extra, StackTrace? stackTrace}) { ... }
}
```

### Regras

- `debug` apenas em desenvolvimento (removido em release via `kDebugMode`)
- `error` sempre acompanhado de `stackTrace` e enviado ao Sentry em produção
- Nunca logar dados sensíveis (tokens, senhas, dados pessoais)
- Formato estruturado: `[FEATURE][ACTION] mensagem — {extra}`

---

## 24. OBSERVABILIDADE

### Sentry

```dart
// main.dart / bootstrap.dart
await SentryFlutter.init(
  (options) {
    options.dsn = Env.sentryDsn;
    options.tracesSampleRate = 0.2;  // 20% de transações rastreadas
    options.environment = Env.environment;
  },
  appRunner: () => runApp(ProviderScope(child: App())),
);
```

### Métricas a monitorar

- Crash-free rate > 99.5%
- Tempo médio de round-trip de movimentos < 300ms
- Taxa de erros de Realtime (desconexões)
- Funil de matchmaking (join_queue → match_found → game_started)
- Retenção D1, D7, D30

---

## 25. REGRAS DE PERFORMANCE

### Flutter

- Toda lista longa usa `ListView.builder` ou `SliverList` — nunca `Column` com children
- Imagens usam `cached_network_image` — nunca `Image.network` direto
- `RepaintBoundary` ao redor de componentes Flame e animações isoladas
- `const` em widgets estáticos — obrigatório (lint enforça)
- Evitar `setState` em favor de Riverpod para tudo acima de estado local trivial

### Flame / Game Loop

- Target: 60fps constante em devices mid-range (Snapdragon 665+, A13+)
- Sprites pré-carregados no `onLoad` — nunca carregar assets em runtime durante jogo
- Pool de objetos para partículas — nunca instanciar/destruir em loop
- `update()` só processa lógica quando necessário (flag `isDirty`)
- Flame isolado em `GameWidget` com `backgroundTransparency` configurado

### Supabase / Rede

- Queries com `select()` explícito — nunca `select('*')` em produção
- Paginação em listas longas (ranking): `range(from, to)`
- Cache de feature flags com TTL de 5 minutos
- Debounce de 300ms em inputs de busca

---

## 26. REGRAS DE SEGURANÇA

- RLS habilitado em todas as tabelas — sem exceção
- `anon` key no client — `service_role` apenas em Edge Functions server-side
- Validação de movimentos no servidor (Edge Function) — client-side é apenas UX
- Rate limiting nas Edge Functions via headers (`X-RateLimit`)
- Inputs sanitizados antes de qualquer query
- Variáveis de ambiente via `flutter_dotenv` — nunca hardcodadas no código
- `.env` no `.gitignore` — obrigatório
- Tokens nunca logados
- Revisão de dependências antes de adicionar: verificar pub.dev score, manutenção, issues de segurança

---

## 27. TESTES

### Pirâmide de testes

```
         /\
        /E2E\          ← 5%  — Patrol (fluxos críticos)
       /──────\
      / Widget \       ← 20% — flutter_test
     /────────────\
    / Unit Tests   \   ← 75% — dart test (domain + data)
   /────────────────\
```

### Cobertura mínima obrigatória

- Domain (entities, use cases, value objects): **90%**
- Data (repositories, mappers): **80%**
- Presentation (providers): **70%**
- Flame components: **50%** (lógica testável isolada)

### Padrões de teste

```dart
// Nomenclatura obrigatória
// "deve [comportamento esperado] quando [condição]"
test('deve retornar InvalidWallPlacementFailure quando parede bloqueia caminho', () async {
  // Arrange
  final sut = PlaceWall(mockRepository, mockValidateWallPlacement);
  when(() => mockValidateWallPlacement(any())).thenAnswer((_) async => Left(InvalidWallPlacementFailure()));

  // Act
  final result = await sut(tPlaceWallParams);

  // Assert
  expect(result, Left(isA<InvalidWallPlacementFailure>()));
  verifyNever(() => mockRepository.placeWall(any()));
});
```

### Fakes e Fixtures

- `test/helpers/fakes/` — implementações fake de repositórios e datasources
- `test/helpers/fixtures/` — JSON fixtures para testes de desserialização
- Nunca testar com dados reais do Supabase — usar mocks sempre

---

## 28. CI/CD E DEPLOY

### Pipeline (GitHub Actions)

```yaml
# .github/workflows/ci.yml
on: [push, pull_request]

jobs:
  quality:
    steps:
      - flutter analyze          # lint estrito
      - dart format --set-exit-if-changed .
      - flutter test --coverage  # roda todos os testes
      - coverage check (mínimo 80% geral)

  build_android:
    needs: quality
    steps:
      - flutter build appbundle --release
      - upload artifact

  build_ios:
    needs: quality
    runs-on: macos-latest
    steps:
      - flutter build ipa --release
      - upload artifact

  deploy_supabase:
    needs: quality
    steps:
      - supabase db push        # aplica migrations
      - supabase functions deploy
```

### Ambientes

| Ambiente | Branch | Supabase Project | Descrição |
|---|---|---|---|
| `development` | `dev` | quoridor-dev | Desenvolvimento local/PR |
| `staging` | `staging` | quoridor-staging | QA e testes integrados |
| `production` | `main` | quoridor-prod | App em produção |

### Deploy mobile

- **Android:** Google Play Internal Track → Closed Testing → Production
- **iOS:** TestFlight → App Store
- Fastlane para automação de upload e metadados
- Versão bumped automaticamente via CI (patch em merge para main)

---

## 29. VERSIONAMENTO

### Semântico

```
MAJOR.MINOR.PATCH+BUILD
Ex: 1.3.2+47

MAJOR → mudança incompatível de protocolo (ex: novo formato de board_state)
MINOR → nova feature para o usuário
PATCH → bugfix, ajuste visual, melhoria de performance
BUILD → incrementado automaticamente pelo CI
```

### Git Flow

```
main          → produção (protegida, só merge via PR)
staging       → ambiente de QA
dev           → integração de desenvolvimento
feature/xxx   → novas features (branch de dev)
fix/xxx       → correções
chore/xxx     → infra, tooling, docs
```

---

## 30. PADRÕES DE COMMITS

### Formato: Conventional Commits

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Types obrigatórios

```
feat      → nova funcionalidade
fix       → correção de bug
refactor  → refatoração sem mudança de comportamento
test      → adição/modificação de testes
docs      → documentação
chore     → tooling, CI, dependências
perf      → melhoria de performance
style     → formatação, sem mudança lógica
revert    → reverter commit anterior
```

### Exemplos

```
feat(game): adiciona validação BFS de anti-bloqueio de parede
fix(auth): corrige loop infinito no stream de autenticação anônima
feat(matchmaking): implementa fila ranqueada com ELO ±200
test(domain): adiciona testes para PlaceWall e MovePawn use cases
chore(ci): configura deploy automático de Edge Functions
perf(flame): implementa object pool para partículas de parede
```

---

## 31. ORGANIZAÇÃO DE FEATURES

Cada feature deve ser completamente auto-contida:

```
feature/
├── domain/
│   ├── entities/       — objetos de negócio imutáveis
│   ├── value_objects/  — primitivos com validação
│   ├── repositories/   — contratos (interfaces)
│   └── usecases/       — regras de negócio (uma classe por caso de uso)
├── data/
│   ├── datasources/    — acesso a Supabase e Hive
│   ├── models/         — DTOs (serialização/deserialização)
│   ├── mappers/        — conversão Model ↔ Entity
│   └── repositories/   — implementações concretas
└── presentation/
    ├── providers/      — estado reativo (Riverpod)
    ├── screens/        — páginas completas
    ├── widgets/        — componentes reutilizáveis da feature
    └── game_components/ — (apenas em feature/game) Flame components
```

### Dependências entre features

- Features **nunca importam diretamente** umas das outras
- Comunicação via providers compartilhados em `core/providers/`
- Exceção: `auth` pode ser consumida por qualquer feature via `currentUserProvider`

---

## 32. FLUXO DE TRABALHO (TASKS)

### Antes de iniciar qualquer implementação

1. Ler o estado atual no Graphify
2. Validar impacto arquitetural da task
3. Listar arquivos que serão criados/modificados
4. Identificar dependências (o que precisa existir antes)

### Estrutura obrigatória de cada task

```markdown
## Task: [Nome da Task]

### Objetivo
[O que será feito e por quê]

### Arquivos afetados
- `lib/features/game/domain/usecases/place_wall.dart` → CRIAR
- `lib/features/game/data/repositories/game_repository_impl.dart` → MODIFICAR

### Dependências
- Task anterior: [nome] (deve estar 100% concluída)
- Pacotes: [lista]
- Tabelas: [lista]

### Critérios de conclusão
- [ ] Código implementado
- [ ] Testes unitários com cobertura ≥ 90%
- [ ] Build sem erros (`flutter analyze` limpo)
- [ ] Graphify atualizado
- [ ] Documentação inline completa

### Riscos
[Pontos de atenção, edge cases, decisões incertas]

### Impacto arquitetural
[Como essa task afeta o restante do sistema]
```

### Após concluir cada task

1. Rodar `flutter analyze` — zero warnings
2. Rodar `flutter test` — todos passando
3. Atualizar Graphify com novos arquivos, relações e decisões
4. Commitar com mensagem Conventional Commits
5. Só então iniciar a próxima task

---

## 33. GRAPHIFY — FONTE DE VERDADE ESTRUTURAL

O Graphify é o mapa vivo do projeto. Deve ser mantido em `docs/graphify.json` e atualizado a cada task concluída.

### Estrutura do Graphify

```json
{
  "version": "1.0.0",
  "lastUpdated": "2024-01-01T00:00:00Z",
  "modules": {
    "auth": {
      "status": "complete",
      "files": ["lib/features/auth/..."],
      "dependencies": ["supabase"],
      "exposedProviders": ["currentUserProvider", "authNotifierProvider"],
      "dataFlow": "UI → AuthNotifier → SignInWithGoogle → AuthRepositoryImpl → SupabaseAuth"
    },
    "game": {
      "status": "in_progress",
      "files": [...],
      "dependencies": ["auth", "supabase_realtime"],
      "architecturalDecisions": [
        "Validação BFS executada em Edge Function, não no client"
      ]
    }
  },
  "decisions": [
    {
      "id": "ADR-001",
      "title": "Usar Supabase Realtime em vez de Photon",
      "status": "accepted",
      "date": "2024-01-01",
      "rationale": "Elimina dependência externa, integra com RLS e banco existente"
    }
  ]
}
```

### Regras do Graphify

- É a **primeira consulta** antes de qualquer implementação
- Toda mudança estrutural atualiza o Graphify **na mesma task**
- Claude nunca escaneia o projeto inteiro para descobrir estrutura — consulta o Graphify
- Conflito entre Graphify e código real → código real prevalece + Graphify corrigido imediatamente

---

## 34. DOCUMENTAÇÃO OBRIGATÓRIA

### Por tipo de artefato

| Artefato | Documentação mínima |
|---|---|
| Use Case | Docstring descrevendo pré-condições, pós-condições, Failures possíveis |
| Entity / Value Object | Docstring com invariantes e regras de negócio |
| Repository Interface | Docstring em cada método descrevendo contrato |
| Provider | Comentário descrevendo o que o provider representa e seu ciclo de vida |
| Edge Function | README.md dentro da pasta da função |
| Migration SQL | Comentários explicando cada bloco |
| Decisão arquitetural | ADR no Graphify (`decisions[]`) |

### ADR (Architecture Decision Record)

Toda decisão arquitetural relevante deve ser registrada no Graphify com:
- Título
- Contexto (por que foi necessária)
- Decisão (o que foi escolhido)
- Consequências (trade-offs)
- Status: `proposed | accepted | deprecated | superseded`

---

## 35. ESCALABILIDADE

### Supabase

- Supabase free tier suporta até ~500 conexões simultâneas de Realtime
- Quando ultrapassar: upgrade para Pro ($25/mês) — mesma codebase
- Read replicas disponíveis no plano Pro para queries de ranking

### Edge Functions

- Stateless por design — escalam horizontalmente automaticamente
- Timeouts configurados: 10s para matchmaking, 5s para validate-move
- Rate limiting: 60 req/min por usuário para ações de jogo

### Arquitetura preparada para crescer

- Repository pattern permite trocar Supabase por outro backend sem tocar domain
- Feature flags permitem ligar/desligar features sem novo deploy
- Analytics via tabela própria permite migrar para produto dedicado (PostHog, Amplitude) sem refatorar eventos
- Clean Architecture garante que qualquer camada pode ser substituída de forma isolada

---

*Este documento é a fonte principal de verdade arquitetural do projeto. Qualquer divergência entre implementação e este documento deve ser resolvida — ou atualizando o documento (com justificativa) ou corrigindo a implementação. Nunca ignorar a divergência.*