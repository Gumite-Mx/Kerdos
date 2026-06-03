import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/lessons/domain/entities/logro.dart';
import 'package:kerdos/features/lessons/presentation/providers/content_provider.dart';
import 'package:kerdos/features/shared/widgets/kerdos_tab_scaffold.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  static const int _initialPerSection = 3;
  static const int _stepPerSection = 3;
  static const int _initialSections = 3;
  static const int _stepSections = 3;

  final Map<String, int> _visibleCountPerSection = {};
  int _visibleSections = _initialSections;

  @override
  Widget build(BuildContext context) {
    final logrosAsync = ref.watch(logrosProvider);

    return KerdosTabScaffold(
      title: 'Logros',
      showBanner: true,
      onRefresh: () async {
        ref.invalidate(logrosProvider);
        await ref.read(logrosProvider.future);
      },
      bannerContent: logrosAsync.when(
        data: (logros) => _ProgressHeader(logros: logros),
        loading: () => const _ProgressHeaderShimmer(),
        error: (_, __) => const SizedBox.shrink(),
      ),
      child: logrosAsync.when(
        data: (logros) {
          final grupos = _agruparPorCategoria(logros);
          final entries = grupos.entries.toList();

          entries.sort((a, b) {
            final orderA = a.value.fold(0, (int sum, l) => sum + l.orden);
            final orderB = b.value.fold(0, (int sum, l) => sum + l.orden);
            return orderA.compareTo(orderB);
          });

          final visibleEntries = entries.take(_visibleSections).toList();
          final hiddenSections = entries.length - _visibleSections;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...visibleEntries.map(
                (entry) => _AchievementGroup(
                  title: entry.key,
                  logros: entry.value,
                  visibleCount: _visibleCountPerSection.putIfAbsent(
                    entry.key,
                    () => _initialPerSection,
                  ),
                  onShowMore:
                      entry.value.length >
                              (_visibleCountPerSection[entry.key] ??
                                  _initialPerSection)
                          ? () {
                            setState(() {
                              _visibleCountPerSection.update(
                                entry.key,
                                (v) => v + _stepPerSection,
                              );
                            });
                          }
                          : null,
                ),
              ),
              if (hiddenSections > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Center(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _visibleSections += _stepSections;
                        });
                      },
                      child: Text(
                        '+ $hiddenSections secciones más',
                        style: AppTypography.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const _GroupsShimmer(),
        error:
            (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Error al cargar logros',
                  style: AppTypography.textTheme.bodyMedium?.copyWith(
                    color: AppColors.neutral600,
                  ),
                ),
              ),
            ),
      ),
    );
  }

  Map<String, List<Logro>> _agruparPorCategoria(List<Logro> logros) {
    final map = <String, List<Logro>>{};
    for (final l in logros) {
      map.putIfAbsent(l.categoria, () => []).add(l);
    }
    return map;
  }
}

// ──────────────────────────────────────────────────
// Progress Header
// ──────────────────────────────────────────────────

class _ProgressHeader extends StatelessWidget {
  final List<Logro> logros;

  const _ProgressHeader({required this.logros});

  @override
  Widget build(BuildContext context) {
    final total = logros.length;
    final unlocked = logros.where((l) => l.unlocked).length;
    final porcentaje = total == 0 ? 0.0 : unlocked / total;

    return Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [AppColors.neutral800, AppColors.neutral900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: AppColors.neutral600.withValues(alpha: 0.3),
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
                      backgroundColor: AppColors.neutral600,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.white,
                      ),
                    ),
                  ),
                  Text(
                    '${(porcentaje * 100).toInt()}%',
                    style: AppTypography.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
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
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$unlocked de $total logros obtenidos',
                      style: AppTypography.textTheme.bodySmall?.copyWith(
                        color: AppColors.neutral400,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.emoji_events_rounded,
                color: AppColors.white,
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

class _ProgressHeaderShimmer extends StatelessWidget {
  const _ProgressHeaderShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppColors.neutral100,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.neutral200,
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 140,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.neutral200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 100,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.neutral200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────
// Achievement Group
// ──────────────────────────────────────────────────

class _AchievementGroup extends StatelessWidget {
  final String title;
  final List<Logro> logros;
  final int visibleCount;
  final VoidCallback? onShowMore;

  const _AchievementGroup({
    required this.title,
    required this.logros,
    required this.visibleCount,
    this.onShowMore,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = List<Logro>.from(logros)
      ..sort((a, b) => a.orden.compareTo(b.orden));

    final visible = sorted.take(visibleCount).toList();
    final remaining = sorted.length - visible.length;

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
              )
              .animate()
              .fadeIn(duration: 300.ms)
              .slideY(begin: -0.08, end: 0, duration: 300.ms),
        ),
        ...visible.asMap().entries.map(
          (e) => _AchievementCard(logro: e.value, index: e.key),
        ),
        if (remaining > 0 && onShowMore != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Center(
              child: TextButton(
                onPressed: onShowMore,
                child: Text(
                  '+ $remaining más',
                  style: AppTypography.textTheme.bodySmall?.copyWith(
                    color: AppColors.neutral400,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────
// Achievement Card
// ──────────────────────────────────────────────────

class _AchievementCard extends StatelessWidget {
  final Logro logro;
  final int index;

  const _AchievementCard({required this.logro, required this.index});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: logro.unlocked ? AppColors.white : AppColors.neutral50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    logro.unlocked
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
                        logro.unlocked
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : AppColors.neutral200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    logro.iconData,
                    size: 22,
                    color:
                        logro.unlocked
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
                        logro.titulo,
                        style: AppTypography.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              logro.unlocked
                                  ? AppColors.neutral900
                                  : AppColors.neutral400,
                        ),
                      ),
                      Text(
                        logro.descripcion,
                        style: AppTypography.textTheme.bodySmall?.copyWith(
                          color: AppColors.neutral400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (logro.unlocked)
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
          .fadeIn(
            duration: 350.ms,
            delay: (index * 80).ms,
            curve: Curves.easeOutCubic,
          )
          .slideY(
            begin: 0.15,
            end: 0,
            duration: 350.ms,
            delay: (index * 80).ms,
            curve: Curves.easeOutBack,
          ),
    );
  }
}

class _GroupsShimmer extends StatelessWidget {
  const _GroupsShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        4,
        (index) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 8, bottom: 12),
              child: Container(
                width: 100,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.neutral200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            ...List.generate(
              3,
              (_) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.neutral50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.neutral200),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
