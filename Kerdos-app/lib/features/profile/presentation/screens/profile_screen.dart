import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_spacing.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_provider.dart';
import 'package:kerdos/features/shared/widgets/kerdos_button.dart';
import 'package:kerdos/features/shared/widgets/kerdos_tab_scaffold.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final authNotifier = ref.watch(authNotifierProvider.notifier);

    return KerdosTabScaffold(
      title: 'Perfil',
      child: Column(
        children: [
          _UserHeader(user: user),
          const SizedBox(height: 28),
          _StatsSection(user: user),
          const SizedBox(height: 28),
          _LogoutButton(authNotifier: authNotifier),
          const SizedBox(height: 16),
          _VersionInfo(),
        ],
      ),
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
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(3),
              child: CircleAvatar(
                radius: 53,
                backgroundColor: AppColors.white,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  backgroundImage:
                      user?.avatarUrl != null
                          ? NetworkImage(user!.avatarUrl!)
                          : null,
                  child:
                      user?.avatarUrl == null
                          ? const Icon(
                            Icons.person,
                            size: 50,
                            color: AppColors.primary,
                          )
                          : null,
                ),
              ),
            ).animate().scaleXY(
              begin: 0.8,
              end: 1.0,
              duration: 400.ms,
              curve: Curves.easeOutBack,
            ),
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2.5),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 13,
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
      _StatGridItem(
        icon: Icons.local_fire_department_rounded,
        label: 'Racha actual',
        value: '${user?.rachaActual ?? 0}',
        color: AppColors.secondary,
        delay: 400,
      ),
      _StatGridItem(
        icon: Icons.trending_up_rounded,
        label: 'Racha máxima',
        value: '${user?.rachaMaxima ?? 0}',
        color: AppColors.secondary,
        delay: 480,
      ),
      _StatGridItem(
        icon: Icons.monetization_on_rounded,
        label: 'Monedas',
        value: '${user?.monedas ?? 0}',
        color: AppColors.secondary,
        delay: 560,
      ),
      _StatGridItem(
        icon: Icons.calendar_month_rounded,
        label: 'Miembro desde',
        value: fechaStr,
        color: AppColors.primary,
        delay: 640,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.6,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        children: stats,
      ),
    );
  }
}

class _StatGridItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final int delay;

  const _StatGridItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            boxShadow: [
              BoxShadow(
                color: AppColors.neutral900.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 16, color: color),
                  ),
                  const Spacer(),
                  Text(
                    value,
                    style: AppTypography.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 300.ms, delay: delay.ms)
        .slideY(begin: 0.08, end: 0, duration: 300.ms, delay: delay.ms);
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
