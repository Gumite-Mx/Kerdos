import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_spacing.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';
import 'package:kerdos/features/lessons/presentation/providers/content_provider.dart';
import 'package:kerdos/features/lessons/presentation/widgets/lesson_path.dart';
import 'package:kerdos/features/shared/widgets/shimmer_loading.dart';

class ModulePathScreen extends ConsumerWidget {
  final String moduloId;

  const ModulePathScreen({super.key, required this.moduloId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulosAsync = ref.watch(modulosProvider);
    final leccionesAsync = ref.watch(leccionesPorModuloProvider(moduloId));
    final progresoAsync = ref.watch(progresoProvider);

    return Scaffold(
      appBar: AppBar(
        title: modulosAsync.when(
          data: (modulos) {
            final modulo = modulos.where((m) => m.id == moduloId).firstOrNull;
            return Text(
              modulo?.titulo ?? 'Lecciones',
              style: AppTypography.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            );
          },
          loading: () => const Text('Cargando...'),
          error: (_, __) => const Text('Lecciones'),
        ),
        surfaceTintColor: Colors.transparent,
      ),
      body: _buildBody(
        context,
        ref,
        modulosAsync,
        leccionesAsync,
        progresoAsync,
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Modulo>> modulosAsync,
    AsyncValue<List<Leccion>> leccionesAsync,
    AsyncValue<Map<String, bool>> progresoAsync,
  ) {
    return leccionesAsync.when(
      data: (lecciones) {
        final progreso = progresoAsync.valueOrNull ?? {};

        final moduloOpt =
            modulosAsync.valueOrNull
                ?.where((m) => m.id == moduloId)
                .firstOrNull;

        if (moduloOpt == null || lecciones.isEmpty) {
          return const Center(
            child: Text(
              'No hay lecciones disponibles',
              style: TextStyle(color: AppColors.neutral400),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sp5),
          child: LessonPath(
            modulo: moduloOpt,
            lecciones: lecciones,
            progreso: progreso,
          ),
        );
      },
      loading:
          () => const Padding(
            padding: EdgeInsets.all(24),
            child: _ShimmerPlaceholder(),
          ),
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
    );
  }
}

class _ShimmerPlaceholder extends StatelessWidget {
  const _ShimmerPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading.dashboard();
  }
}
