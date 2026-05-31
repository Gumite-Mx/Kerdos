import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/auth/domain/repositories/auth_repository.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_provider.dart';
import 'package:kerdos/features/shared/widgets/kerdos_button.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (next is AuthAuthenticated) {
        context.go('/home');
      } else if (next is AuthError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              next.failure.message,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AuthLoading;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),
              _buildLogo(),
              const SizedBox(height: 24),
              _buildHeadline(),
              const SizedBox(height: 12),
              _buildSubtitle(),
              const Spacer(flex: 2),
              KerdosButton.google(
                    label: isLoading ? 'Conectando...' : 'Continuar con Google',
                    onPressed:
                        isLoading
                            ? null
                            : () =>
                                ref
                                    .read(authNotifierProvider.notifier)
                                    .signInWithGoogle(),
                    isLoading: isLoading,
                  )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 400.ms)
                  .slideY(begin: 0.15, end: 0, duration: 400.ms, delay: 400.ms),
              const SizedBox(height: 16),
              Text(
                'Al continuar, aceptas nuestros Términos\ny Política de Privacidad',
                textAlign: TextAlign.center,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColors.neutral400,
                  height: 1.4,
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 600.ms),
              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Icon(
        Icons.trending_up_rounded,
        size: 48,
        color: AppColors.primary,
      ),
    ).animate().scaleXY(
      begin: 0.7,
      end: 1.0,
      duration: 500.ms,
      curve: Curves.easeOutBack,
    );
  }

  Widget _buildHeadline() {
    return Text(
          'Tu viaje financiero\nempieza aquí',
          textAlign: TextAlign.center,
          style: AppTypography.textTheme.displayMedium?.copyWith(
            color: AppColors.neutral900,
            fontWeight: FontWeight.w700,
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: 150.ms)
        .slideY(begin: 0.1, end: 0, duration: 400.ms, delay: 150.ms);
  }

  Widget _buildSubtitle() {
    return Text(
          'Aprende, invierte y cumple tus metas\nen español, para México',
          textAlign: TextAlign.center,
          style: AppTypography.textTheme.bodyMedium?.copyWith(
            color: AppColors.neutral600,
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: 250.ms)
        .slideY(begin: 0.1, end: 0, duration: 400.ms, delay: 250.ms);
  }
}
