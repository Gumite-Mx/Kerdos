import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_spacing.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_provider.dart';
import 'package:kerdos/features/profile/presentation/providers/profile_provider.dart';
import 'package:kerdos/features/settings/presentation/providers/notification_provider.dart';
import 'package:kerdos/features/shared/widgets/kerdos_button.dart';
import 'package:kerdos/features/shared/widgets/kerdos_tab_scaffold.dart';
import 'package:kerdos/features/shared/widgets/shimmer_loading.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final authNotifier = ref.watch(authNotifierProvider.notifier);

    return KerdosTabScaffold(
      title: 'Perfil',
      onRefresh: () async {
        await authNotifier.refreshUser();
      },
      child:
          user == null
              ? const _ProfileShimmer()
              : Column(
                children: [
                  _UserHeader(user: user),
                  const SizedBox(height: 28),
                  _StatsSection(user: user),
                  const SizedBox(height: 28),
                  const _SettingsSection(),
                  const SizedBox(height: 28),
                  const _AccountSection(),
                  const SizedBox(height: 28),
                  _LogoutButton(authNotifier: authNotifier),
                  const SizedBox(height: 16),
                  const _VersionInfo(),
                ],
              ),
    );
  }
}

class _ProfileShimmer extends StatelessWidget {
  const _ProfileShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        ShimmerLoading.circle(radius: 53),
        const SizedBox(height: 14),
        ShimmerLoading.text(lines: 1),
        const SizedBox(height: 4),
        ShimmerLoading.text(lines: 1),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(child: ShimmerLoading.card()),
            const SizedBox(width: 10),
            Expanded(child: ShimmerLoading.card()),
          ],
        ),
        const SizedBox(height: 28),
        ShimmerLoading.card(),
        const SizedBox(height: 28),
        ShimmerLoading.card(),
      ],
    );
  }
}

class _UserHeader extends StatelessWidget {
  final UserEntity user;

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
                      user.avatarUrl != null
                          ? NetworkImage(user.avatarUrl!)
                          : null,
                  child:
                      user.avatarUrl == null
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
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => context.push('/editar-perfil'),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neutral900.withValues(alpha: 0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          user.nombre,
          style: AppTypography.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
        const SizedBox(height: 4),
        Text(
          user.email,
          style: AppTypography.textTheme.bodySmall?.copyWith(
            color: AppColors.neutral600,
          ),
        ).animate().fadeIn(duration: 300.ms, delay: 300.ms),
      ],
    );
  }
}

class _StatsSection extends StatelessWidget {
  final UserEntity user;

  const _StatsSection({required this.user});

  @override
  Widget build(BuildContext context) {
    final fecha = user.fechaRegistro;
    final fechaStr = '${fecha.day}/${fecha.month}/${fecha.year}';

    final stats = [
      _StatGridItem(
        icon: Icons.trending_up_rounded,
        label: 'Racha máxima',
        value: '${user.rachaMaxima}',
        color: AppColors.secondary,
        delay: 400,
      ),
      _StatGridItem(
        icon: Icons.calendar_month_rounded,
        label: 'Miembro desde',
        value: fechaStr,
        color: AppColors.primary,
        delay: 560,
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

class _SettingsSection extends ConsumerWidget {
  const _SettingsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificaciones = ref.watch(notificationPermissionProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              const Icon(
                Icons.settings_rounded,
                size: 18,
                color: AppColors.neutral600,
              ),
              const SizedBox(width: 8),
              Text(
                'Configuración',
                style: AppTypography.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.neutral600,
                ),
              ),
            ],
          ),
        ),
        Container(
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
          child: SwitchListTile(
            value: notificaciones,
            onChanged: (value) async {
              if (value) {
                await ref
                    .read(notificationPermissionProvider.notifier)
                    .requestPermission();
              } else {
                await launchUrl(
                  Uri.parse('app-settings:'),
                  mode: LaunchMode.externalApplication,
                );
              }
            },
            title: const Text('Notificaciones'),
            subtitle: const Text('Recibe recordatorios y novedades'),
            secondary: const Icon(
              Icons.notifications_rounded,
              color: AppColors.secondary,
            ),
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountSection extends ConsumerWidget {
  const _AccountSection();

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              const Icon(
                Icons.person_rounded,
                size: 18,
                color: AppColors.neutral600,
              ),
              const SizedBox(width: 8),
              Text(
                'Cuenta',
                style: AppTypography.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.neutral600,
                ),
              ),
            ],
          ),
        ),
        Container(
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
            children: [
              ListTile(
                leading: const Icon(
                  Icons.description_rounded,
                  color: AppColors.secondary,
                ),
                title: const Text('Términos y Condiciones'),
                trailing: const Icon(Icons.chevron_right_rounded),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.radiusMd),
                  ),
                ),
                onTap: () => _openUrl('https://kerdos.com/terminos'),
              ),
              Divider(height: 1, indent: 56, color: AppColors.neutral100),
              ListTile(
                leading: const Icon(
                  Icons.lock_rounded,
                  color: AppColors.secondary,
                ),
                title: const Text('Política de Privacidad'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _openUrl('https://kerdos.com/privacidad'),
              ),
              Divider(height: 1, indent: 56, color: AppColors.neutral100),
              ListTile(
                leading: Icon(
                  Icons.delete_forever_rounded,
                  color: AppColors.wine,
                ),
                title: Text(
                  'Eliminar cuenta',
                  style: TextStyle(color: AppColors.wine),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.wine,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppSpacing.radiusMd),
                  ),
                ),
                onTap: () => _confirmDelete(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Eliminar cuenta'),
          content: const Text(
            'Se eliminarán todos tus datos, progreso, monedas y logros.\n\n'
            'Tu cuenta se eliminará automáticamente en 7 días. '
            'Si deseas recuperarla, contacta a soporte antes de esa fecha.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'Solicitar eliminación',
                style: TextStyle(color: AppColors.wine),
              ),
            ),
          ],
        ),
  );

  if (confirm == true && context.mounted) {
    final ok =
        await ref.read(profileNotifierProvider.notifier).requestDeletion();
    if (ok && context.mounted) {
      final notifier = ref.read(authNotifierProvider.notifier);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Solicitud recibida. Tu cuenta será eliminada en 7 días.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await notifier.signOut();
      if (context.mounted) context.go('/login');
    }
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
  const _VersionInfo();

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
