import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_spacing.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/lessons/presentation/providers/content_provider.dart';
import 'package:kerdos/features/shared/widgets/kerdos_tab_scaffold.dart';
import 'package:kerdos/features/shared/widgets/shimmer_loading.dart';

class LessonsScreen extends ConsumerWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulosAsync = ref.watch(modulosConLeccionesProvider);
    final progresoAsync = ref.watch(progresoProvider);

    return KerdosTabScaffold(
      title: 'El Bosque Financiero',
      showBanner: true,
      bannerContent: modulosAsync.when(
        data: (modulosConLecciones) {
          final progreso = progresoAsync.valueOrNull ?? {};
          final totalCompletadas = progreso.values.where((v) => v).length;
          final totalLecciones = modulosConLecciones.fold<int>(
            0,
            (sum, m) => sum + m.$2.length,
          );
          return _ForestHeader(
            completadas: totalCompletadas,
            total: totalLecciones,
          );
        },
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
      ),
      child: modulosAsync.when(
        data: (modulosConLecciones) {
          final progreso = progresoAsync.valueOrNull ?? {};

          return Column(
            children:
                modulosConLecciones.asMap().entries.map((entry) {
                  final i = entry.key;
                  final modulo = entry.value.$1;
                  final lecciones = entry.value.$2;
                  final completadas =
                      lecciones.where((l) => progreso[l.id] == true).length;

                  return _TopicCard(
                    titulo: modulo.titulo,
                    descripcion: modulo.descripcion,
                    colorHex: modulo.colorHex,
                    completadas: completadas,
                    total: lecciones.length,
                    index: i,
                    onTap: () => context.push('/tema/${modulo.id}'),
                  );
                }).toList(),
          );
        },
        loading: () => const _ForestLoading(),
        error:
            (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Error al cargar: $e',
                  style: AppTypography.textTheme.bodyMedium?.copyWith(
                    color: AppColors.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
      ),
    );
  }
}

class _ForestHeader extends StatelessWidget {
  final int completadas;
  final int total;

  const _ForestHeader({required this.completadas, required this.total});

  @override
  Widget build(BuildContext context) {
    final porcentaje = total > 0 ? completadas / total : 0.0;

    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            gradient: const LinearGradient(
              colors: [AppColors.primaryDark, AppColors.forest],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.forest.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: const Icon(
                      Icons.forest_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tu progreso',
                          style: AppTypography.textTheme.labelSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                        Text(
                          '$completadas de $total lecciones',
                          style: AppTypography.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(porcentaje * 100).toInt()}%',
                    style: AppTypography.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: porcentaje,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.1, end: 0, duration: 400.ms);
  }
}

class _TopicCard extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final String colorHex;
  final int completadas;
  final int total;
  final int index;
  final VoidCallback onTap;

  const _TopicCard({
    required this.titulo,
    required this.descripcion,
    required this.colorHex,
    required this.completadas,
    required this.total,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(colorHex);
    final porcentaje = total > 0 ? completadas / total : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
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
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: _buildIcon(color),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: AppTypography.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          descripcion.isNotEmpty
                              ? descripcion
                              : '$completadas/$total lecciones',
                          style: AppTypography.textTheme.bodySmall?.copyWith(
                            color: AppColors.neutral400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: CircularProgressIndicator(
                            value: porcentaje,
                            strokeWidth: 3,
                            backgroundColor: AppColors.neutral200,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                        Text(
                          '${(porcentaje * 100).toInt()}%',
                          style: AppTypography.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: color,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.neutral400,
                    size: 22,
                  ),
                ],
              ),
            )
            .animate()
            .fadeIn(duration: 300.ms, delay: (index * 80).ms)
            .slideX(
              begin: 0.05,
              end: 0,
              duration: 300.ms,
              delay: (index * 80).ms,
            ),
      ),
    );
  }

  Widget _buildIcon(Color color) {
    final lower = titulo.toLowerCase();
    IconData iconData;
    if (lower.contains('ahor')) {
      iconData = Icons.savings_rounded;
    } else if (lower.contains('invers')) {
      iconData = Icons.trending_up_rounded;
    } else if (lower.contains('segur')) {
      iconData = Icons.shield_rounded;
    } else if (lower.contains('credit') || lower.contains('crédit')) {
      iconData = Icons.credit_card_rounded;
    } else if (lower.contains('hipotec')) {
      iconData = Icons.home_rounded;
    } else if (lower.contains('meta') || lower.contains('objetiv')) {
      iconData = Icons.flag_rounded;
    } else {
      iconData = Icons.school_rounded;
    }
    return Icon(iconData, size: 24, color: color);
  }

  Color _parseColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}

class _ForestLoading extends StatelessWidget {
  const _ForestLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ShimmerLoading.dashboard(),
    );
  }
}
