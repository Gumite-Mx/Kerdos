import 'package:flutter/material.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/app/theme/app_spacing.dart';
import 'package:kerdos/features/home/domain/entities/dashboard_data.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';

class TopicGrid extends StatelessWidget {
  final List<ProgresoModulo> progresoModulos;
  final List<Modulo>? modulos;
  final void Function(String titulo)? onTopicTap;

  const TopicGrid({
    super.key,
    required this.progresoModulos,
    this.modulos,
    this.onTopicTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20, bottom: AppSpacing.sp3),
          child: Text(
            'Explora temas',
            style: AppTypography.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: progresoModulos.length,
            itemBuilder: (context, index) {
              final pm = progresoModulos[index];
              final modulo =
                  modulos != null && index < modulos!.length
                      ? modulos![index]
                      : null;
              return _TopicTile(
                titulo: pm.titulo,
                progreso: pm.progreso,
                bloqueado: pm.bloqueado,
                color: modulo != null ? _parseColor(modulo.colorHex) : null,
                icon: modulo?.iconoUrl,
                onTap: pm.bloqueado ? null : () => onTopicTap?.call(pm.titulo),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _parseColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}

class _TopicTile extends StatelessWidget {
  final String titulo;
  final double progreso;
  final bool bloqueado;
  final Color? color;
  final String? icon;
  final VoidCallback? onTap;

  const _TopicTile({
    required this.titulo,
    required this.progreso,
    required this.bloqueado,
    this.color,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.primary;
    final isLocked = bloqueado;

    return GestureDetector(
      onTap: isLocked ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sp4),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.neutral900.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color:
                        isLocked
                            ? AppColors.neutral200
                            : accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      isLocked
                          ? Icon(
                            Icons.lock_rounded,
                            size: 18,
                            color: AppColors.neutral400,
                          )
                          : _buildIcon(accent),
                ),
                const Spacer(),
                if (!isLocked)
                  Text(
                    '${(progreso * 100).toInt()}%',
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              titulo,
              style: AppTypography.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isLocked ? AppColors.neutral400 : AppColors.neutral900,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: isLocked ? 0 : progreso,
                minHeight: 4,
                backgroundColor: AppColors.neutral200,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(Color accent) {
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

    return Icon(iconData, size: 20, color: accent);
  }
}
