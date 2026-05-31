import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/shared/widgets/bottom_nav.dart';
import 'package:kerdos/features/shared/widgets/kerdos_header.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const SizedBox(height: 4),
            const KerdosHeader(title: 'Logros'),
            const SizedBox(height: 16),
            _ProgressHeader(),
            const SizedBox(height: 24),
            ..._achievementGroups.map(
              (group) => _AchievementGroup(
                title: group.title,
                achievements: group.items,
                index: _achievementGroups.indexOf(group),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const KerdosBottomNav(currentIndex: 2),
    );
  }
}

class _AchievementInfo {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool unlocked;

  const _AchievementInfo({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.unlocked = false,
  });
}

class _AchievementGroupData {
  final String title;
  final List<_AchievementInfo> items;

  const _AchievementGroupData({required this.title, required this.items});
}

const _achievementGroups = [
  _AchievementGroupData(
    title: 'Progreso',
    items: [
      _AchievementInfo(
        title: 'Primer paso',
        subtitle: 'Completa tu primera lección',
        icon: Icons.directions_walk_rounded,
        unlocked: true,
      ),
      _AchievementInfo(
        title: 'Estudiante',
        subtitle: 'Completa 5 lecciones',
        icon: Icons.school_rounded,
        unlocked: true,
      ),
      _AchievementInfo(
        title: 'Dedicado',
        subtitle: 'Completa 10 lecciones',
        icon: Icons.auto_stories_rounded,
      ),
      _AchievementInfo(
        title: 'Maestro',
        subtitle: 'Completa todas las lecciones',
        icon: Icons.military_tech_rounded,
      ),
    ],
  ),
  _AchievementGroupData(
    title: 'Rachas',
    items: [
      _AchievementInfo(
        title: 'Consistente',
        subtitle: 'Racha de 3 días',
        icon: Icons.local_fire_department_rounded,
        unlocked: true,
      ),
      _AchievementInfo(
        title: 'Comprometido',
        subtitle: 'Racha de 7 días',
        icon: Icons.local_fire_department_rounded,
      ),
      _AchievementInfo(
        title: 'Imparable',
        subtitle: 'Racha de 30 días',
        icon: Icons.local_fire_department_rounded,
      ),
    ],
  ),
  _AchievementGroupData(
    title: 'Monedas',
    items: [
      _AchievementInfo(
        title: 'Ahorrador',
        subtitle: 'Acumula 100 monedas',
        icon: Icons.monetization_on_rounded,
        unlocked: true,
      ),
      _AchievementInfo(
        title: 'Inversionista',
        subtitle: 'Acumula 500 monedas',
        icon: Icons.account_balance_wallet_rounded,
      ),
      _AchievementInfo(
        title: 'Magnate',
        subtitle: 'Acumula 1000 monedas',
        icon: Icons.diamond_rounded,
      ),
    ],
  ),
  _AchievementGroupData(
    title: 'Temas',
    items: [
      _AchievementInfo(
        title: 'Ahorro',
        subtitle: 'Completa módulo de ahorro',
        icon: Icons.savings_rounded,
      ),
      _AchievementInfo(
        title: 'Inversión',
        subtitle: 'Completa módulo de inversión',
        icon: Icons.trending_up_rounded,
      ),
      _AchievementInfo(
        title: 'Experto',
        subtitle: 'Completa todos los módulos',
        icon: Icons.workspace_premium_rounded,
      ),
    ],
  ),
];

class _ProgressHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final unlockedCount = _achievementGroups.fold<int>(
      0,
      (sum, g) => sum + g.items.where((a) => a.unlocked).length,
    );
    final totalCount = _achievementGroups.fold<int>(
      0,
      (sum, g) => sum + g.items.length,
    );
    final porcentaje = unlockedCount / totalCount;

    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.1),
                AppColors.primary.withValues(alpha: 0.04),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      value: porcentaje,
                      strokeWidth: 5,
                      backgroundColor: AppColors.neutral200,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  Text(
                    '${(porcentaje * 100).toInt()}%',
                    style: AppTypography.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progreso general',
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$unlockedCount de $totalCount logros obtenidos',
                      style: AppTypography.textTheme.bodySmall?.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.emoji_events_rounded,
                color: AppColors.secondary,
                size: 28,
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.05, end: 0, duration: 400.ms);
  }
}

class _AchievementGroup extends StatelessWidget {
  final String title;
  final List<_AchievementInfo> achievements;
  final int index;

  const _AchievementGroup({
    required this.title,
    required this.achievements,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 8, bottom: 12),
          child: Text(
            title,
            style: AppTypography.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ).animate().fadeIn(duration: 300.ms, delay: (index * 100).ms),
        ),
        ...achievements.map((a) {
          final i = achievements.indexOf(a);
          return _AchievementCard(
            achievement: a,
            delay: (index * 100) + (i * 50),
          );
        }),
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final _AchievementInfo achievement;
  final int delay;

  const _AchievementCard({required this.achievement, required this.delay});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color:
                  achievement.unlocked ? AppColors.white : AppColors.neutral50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    achievement.unlocked
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.neutral200,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color:
                        achievement.unlocked
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : AppColors.neutral200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    achievement.icon,
                    size: 22,
                    color:
                        achievement.unlocked
                            ? AppColors.primary
                            : AppColors.neutral400,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        achievement.title,
                        style: AppTypography.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              achievement.unlocked
                                  ? AppColors.neutral900
                                  : AppColors.neutral400,
                        ),
                      ),
                      Text(
                        achievement.subtitle,
                        style: AppTypography.textTheme.bodySmall?.copyWith(
                          color: AppColors.neutral400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (achievement.unlocked)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  )
                else
                  const Icon(
                    Icons.lock_rounded,
                    size: 18,
                    color: AppColors.neutral400,
                  ),
              ],
            ),
          )
          .animate()
          .fadeIn(duration: 300.ms, delay: delay.ms)
          .slideX(begin: 0.05, end: 0, duration: 300.ms, delay: delay.ms),
    );
  }
}
