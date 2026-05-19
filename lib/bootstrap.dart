import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quoridor/core/config/app_config.dart';
import 'package:quoridor/core/config/hive_config.dart';
import 'package:quoridor/core/config/supabase_config.dart';
import 'package:quoridor/core/router/app_router.dart';
import 'package:quoridor/core/theme/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Inicializa todos os serviços e sobe o app.
///
/// Ordem obrigatória:
///   1. dotenv — tudo depende disso
///   2. AppConfig.validate() — falha rápida se .env incompleto
///   3. Hive — antes do Supabase (cache lido offline)
///   4. Supabase — depois do Hive
///   5. Sentry + runApp — por último (precisa do env carregado)
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load();
  AppConfig.validate();

  await HiveConfig.initialize();
  await SupabaseConfig.initialize();

  await SentryFlutter.init(
    (options) => options
      ..dsn = AppConfig.sentryDsn
      ..environment = AppConfig.environment
      ..tracesSampleRate = AppConfig.isProduction ? 0.2 : 1.0,
    appRunner: () => runApp(const ProviderScope(child: _App())),
  );
}

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Quoridor',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
