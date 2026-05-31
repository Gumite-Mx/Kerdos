import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/lessons/presentation/widgets/path_node.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';

class LessonPath extends ConsumerWidget {
  final Modulo modulo;
  final List<Leccion> lecciones;
  final Map<String, bool> progreso;

  LessonPath({
    super.key,
    required this.modulo,
    required this.lecciones,
    required this.progreso,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completadas = lecciones.where((l) => progreso[l.id] == true).length;
    final total = lecciones.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, completadas, total),
        const SizedBox(height: 4),
        _buildPath(context),
      ],
    );
  }

  final _infoKey = GlobalKey();

    Widget _buildHeader(BuildContext context, int completadas, int total) {
    final color = _parseColor(modulo.colorHex);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _buildTopicIcon(color),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  modulo.titulo,
                  style: AppTypography.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.neutral900,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '· $completadas/$total',
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: AppColors.neutral400,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                key: _infoKey,
                onTap: () {
                  final renderBox = _infoKey.currentContext?.findRenderObject() as RenderBox?;
                  if (renderBox == null) return;
                  final position = renderBox.localToGlobal(Offset.zero);
                  _showInfo(context, position, renderBox.size);
                },
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: color,
                ),
              ),
            ],
          )
          .animate()
          .fadeIn(duration: 300.ms)
          .slideY(begin: -0.08, end: 0, duration: 300.ms),
    );
  }

        void _showInfo(BuildContext context, Offset iconPosition, Size iconSize) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) {
        final screenHeight = MediaQuery.of(ctx).size.height;
        final popoverWidth = 220.0;
        final left = (iconPosition.dx + iconSize.width / 2) - popoverWidth / 2;
        final clampedLeft = left.clamp(8, MediaQuery.of(ctx).size.width - popoverWidth - 8);

        return GestureDetector(
          onTap: () => entry.remove(),
          behavior: HitTestBehavior.opaque,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => entry.remove(),
                ),
              ),
              Positioned(
                left: clampedLeft as double,
                bottom: screenHeight - iconPosition.dy + 6,
                child: GestureDetector(
                  onTap: () => entry.remove(),
                  child: Container(
                    constraints: BoxConstraints(maxWidth: popoverWidth),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      modulo.descripcion.isNotEmpty
                          ? modulo.descripcion
                          : 'No hay descripción disponible para este tema.',
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColors.neutral600,
                        height: 1.4,
                        fontSize: 12,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    overlay.insert(entry);
  }

  Widget _buildPath(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: lecciones.length,
      itemBuilder: (context, index) {
        final leccion = lecciones[index];
        final estado = _determinarEstado(leccion.id, progreso, lecciones);
        final duracionMin = leccion.duracionSeg ~/ 60;
        final duracionStr =
            duracionMin > 0 ? '$duracionMin min' : '${leccion.duracionSeg}s';

        NodeState nodeState;
        switch (estado) {
          case EstadoLeccion.completado:
            nodeState = NodeState.completed;
          case EstadoLeccion.disponible:
            nodeState = NodeState.available;
          case EstadoLeccion.bloqueado:
            nodeState = NodeState.locked;
        }

        final color = _parseColor(modulo.colorHex);

        return PathNode(
              title: leccion.titulo,
              subtitle: duracionStr,
              state: nodeState,
              isLast: index == lecciones.length - 1,
              accentColor: color,
              onTap:
                  nodeState == NodeState.available
                      ? () => context.push('/leccion/${leccion.id}')
                      : null,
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
            );
      },
    );
  }

  EstadoLeccion _determinarEstado(
    String leccionId,
    Map<String, bool> progreso,
    List<Leccion> lecciones,
  ) {
    if (progreso[leccionId] == true) return EstadoLeccion.completado;

    final idx = lecciones.indexWhere((l) => l.id == leccionId);
    if (idx == 0) return EstadoLeccion.disponible;

    final anterior = lecciones[idx - 1];
    if (progreso[anterior.id] == true) return EstadoLeccion.disponible;

    return EstadoLeccion.bloqueado;
  }

  Color _parseColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  Widget _buildTopicIcon(Color color) {
    final lower = modulo.titulo.toLowerCase();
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
    return Icon(iconData, size: 22, color: color);
  }
}

enum EstadoLeccion { bloqueado, disponible, completado }
