import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_provider.dart';
import 'package:kerdos/features/shared/widgets/bottom_nav.dart';
import 'package:kerdos/features/shared/widgets/kerdos_button.dart';
import 'package:kerdos/features/shared/widgets/kerdos_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final authNotifier = ref.watch(authNotifierProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const SizedBox(height: 4),
            const KerdosHeader(title: 'Perfil'),
            const SizedBox(height: 16),
            _UserHeader(user: user),
            const SizedBox(height: 32),
            _StatsSection(user: user),
            const SizedBox(height: 32),
            _LogoutButton(authNotifier: authNotifier),
            const SizedBox(height: 16),
            _VersionInfo(),
          ],
        ),
      ),
      bottomNavigationBar: const KerdosBottomNav(currentIndex: 3),
    );
  }
}

class _UserHeader extends StatelessWidget {
  final UserEntity? user;

  const _UserHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              backgroundImage:
                  user?.avatarUrl != null
                      ? NetworkImage(user!.avatarUrl!)
                      : null,
              child:
                  user?.avatarUrl == null
                      ? const Icon(
                        Icons.person,
                        size: 48,
                        color: AppColors.primary,
                      )
                      : null,
            ).animate().scaleXY(
              begin: 0.8,
              end: 1.0,
              duration: 400.ms,
              curve: Curves.easeOutBack,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          user?.nombre ?? 'Usuario',
          style: AppTypography.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
        const SizedBox(height: 4),
        Text(
          user?.email ?? '',
          style: AppTypography.textTheme.bodySmall?.copyWith(
            color: AppColors.neutral600,
          ),
        ).animate().fadeIn(duration: 300.ms, delay: 300.ms),
      ],
    );
  }
}

class _StatsSection extends StatelessWidget {
  final UserEntity? user;

  const _StatsSection({required this.user});

  @override
  Widget build(BuildContext context) {
    final fecha = user?.fechaRegistro;
    final fechaStr =
        fecha != null ? '${fecha.day}/${fecha.month}/${fecha.year}' : '—';

    final stats = [
      _StatItem(
        icon: Icons.local_fire_department_rounded,
        label: 'Racha actual',
        value: '${user?.rachaActual ?? 0} días',
        color: AppColors.secondary,
      ),
      _StatItem(
        icon: Icons.local_fire_department_rounded,
        label: 'Racha máxima',
        value: '${user?.rachaMaxima ?? 0} días',
        color: AppColors.secondary,
      ),
      _StatItem(
        icon: Icons.monetization_on_rounded,
        label: 'Total de monedas',
        value: '${user?.monedas ?? 0}',
        color: AppColors.secondary,
      ),
      _StatItem(
        icon: Icons.calendar_month_rounded,
        label: 'Miembro desde',
        value: fechaStr,
        color: AppColors.primary,
      ),
    ];

    return Column(
      children:
          stats.asMap().entries.map((entry) {
            final i = entry.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: entry.value
                  .animate()
                  .fadeIn(duration: 300.ms, delay: (400 + i * 80).ms)
                  .slideX(
                    begin: 0.05,
                    end: 0,
                    duration: 300.ms,
                    delay: (400 + i * 80).ms,
                  ),
            );
          }).toList(),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.neutral900.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: AppTypography.textTheme.bodyMedium?.copyWith(
                color: AppColors.neutral600,
              ),
            ),
          ),
          Text(
            value,
            style: AppTypography.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoutButton extends ConsumerWidget {
  final AuthNotifier authNotifier;

  const _LogoutButton({required this.authNotifier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return KerdosButton.wine(
      label: 'Cerrar sesión',
      icon: Icons.logout_rounded,
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder:
              (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text('Cerrar sesión'),
                content: const Text(
                  '¿Estás seguro de que deseas cerrar sesión?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text('Cancelar'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(
                      'Cerrar sesión',
                      style: TextStyle(color: AppColors.wine),
                    ),
                  ),
                ],
              ),
        );
        if (confirm == true) {
          await authNotifier.signOut();
          if (context.mounted) {
            context.go('/login');
          }
        }
      },
    ).animate().fadeIn(duration: 400.ms, delay: 800.ms);
  }
}

class _VersionInfo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Kerdos v1.0.0',
        style: AppTypography.textTheme.bodySmall?.copyWith(
          color: AppColors.neutral400,
        ),
      ),
    ).animate().fadeIn(duration: 300.ms, delay: 900.ms);
  }
}
