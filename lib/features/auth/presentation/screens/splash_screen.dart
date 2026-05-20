import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_typography.dart';
import 'package:quoridor/core/widgets/app_loading.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';

/// Tela inicial do app.
///
/// Responsabilidades:
///   1. Se há sessão ativa → navega para `/home` imediatamente.
///   2. Se não há sessão → chama `signInAnonymously()` automaticamente.
///
/// Esta é a **única** tela que chama `signInAnonymous`.
/// Após ela, o app sempre tem um `UserEntity` disponível.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // ignore: discarded_futures -- initState não suporta async
    _init();
  }

  Future<void> _init() async {
    // Aguarda a primeira emissão do stream (sessão existente ou null).
    final user = await ref.read(currentUserProvider.future);
    if (!mounted) return;

    if (user == null) {
      // Sem sessão — cria anônima automaticamente.
      await ref.read(authNotifierProvider.notifier).signInAnonymous();
      if (!mounted) return;
    }

    // Independente do resultado, vai para /home.
    // O GoRouter exibirá erro caso signInAnonymous falhe —
    // caso anormal de rede totalmente indisponível.
    context.go(RouteConstants.home);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: _SplashBody(),
    );
  }
}

class _SplashBody extends StatelessWidget {
  const _SplashBody();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Logo(),
          SizedBox(height: 40),
          AppLoading(),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.grid_on,
            color: AppColors.textPrimary,
            size: 48,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Quoridor',
          style: AppTypography.heading1.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
