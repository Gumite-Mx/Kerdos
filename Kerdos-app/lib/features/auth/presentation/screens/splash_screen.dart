import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/auth/domain/repositories/auth_repository.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() {});
    });
  }

  void _navigateBasedOnAuth(AuthState state) {
    if (!mounted) return;
    if (state is AuthAuthenticated) {
      context.go('/home');
    } else if (state is AuthUnauthenticated || state is AuthError) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (prev is AuthInitial ||
          prev is AuthLoading ||
          prev is AuthUnauthenticated) {
        _navigateBasedOnAuth(next);
      }
    });

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.forest,
              AppColors.primaryDark,
              AppColors.primary,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLogo(),
                const SizedBox(height: 24),
                _buildTitle(),
                const SizedBox(height: 48),
                _buildLoader(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(26),
          ),
          child: const Icon(
            Icons.trending_up_rounded,
            size: 56,
            color: Colors.white,
          ),
        )
        .animate()
        .scaleXY(
          begin: 0.6,
          end: 1.0,
          duration: 600.ms,
          curve: Curves.easeOutBack,
        )
        .rotate(
          begin: -0.3,
          end: 0,
          duration: 600.ms,
          curve: Curves.easeOutBack,
        );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
              'Kerdos',
              style: AppTypography.textTheme.displayMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            )
            .animate()
            .fadeIn(duration: 400.ms, delay: 400.ms)
            .slideY(begin: 0.2, end: 0, duration: 400.ms, delay: 400.ms),
        const SizedBox(height: 8),
        Text(
              'Gana el control de tu dinero',
              style: AppTypography.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
              ),
            )
            .animate()
            .fadeIn(duration: 400.ms, delay: 600.ms)
            .slideY(begin: 0.2, end: 0, duration: 400.ms, delay: 600.ms),
      ],
    );
  }

  Widget _buildLoader() {
    return SizedBox(
      width: 120,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: const LinearProgressIndicator(
          backgroundColor: Color(0x33FFFFFF),
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms, delay: 800.ms);
  }
}
