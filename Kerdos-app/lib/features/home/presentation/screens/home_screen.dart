import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_spacing.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_provider.dart';
import 'package:kerdos/features/home/domain/entities/dashboard_data.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';
import 'package:kerdos/features/lessons/presentation/providers/content_provider.dart';
import 'package:kerdos/features/lessons/presentation/widgets/lesson_path.dart';
import 'package:kerdos/features/shared/widgets/kerdos_header.dart';
import 'package:kerdos/features/shared/widgets/kerdos_tab_scaffold.dart';
import 'package:kerdos/features/shared/widgets/shimmer_loading.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _selectedModuloId;
  bool _isSelectorOpen = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _initSelectedModulo());
  }

  Future<void> _initSelectedModulo() async {
    final modulos = await ref.read(modulosProvider.future);
    if (modulos.isNotEmpty && _selectedModuloId == null) {
      setState(() => _selectedModuloId = modulos.first.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final dashboardAsync = ref.watch(dashboardDataProvider);
    final modulosAsync = ref.watch(modulosProvider);

    final leccionesAsync =
        _selectedModuloId != null
            ? ref.watch(leccionesPorModuloProvider(_selectedModuloId!))
            : null;
    final progresoAsync = ref.watch(progresoProvider);

    return KerdosTabScaffold(
      bodyPadding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          dashboardAsync.when(
            data:
                (data) => _DashboardContent(
                  data: data,
                  modulosAsync: modulosAsync,
                  leccionesAsync: leccionesAsync,
                  progreso: progresoAsync.valueOrNull ?? {},
                  isSelectorOpen: _isSelectorOpen,
                  selectedModuloId: _selectedModuloId,
                  onToggleSelector:
                      () => setState(() => _isSelectorOpen = !_isSelectorOpen),
                  onSelectModulo:
                      (id) => setState(() {
                        _selectedModuloId = id;
                        _isSelectorOpen = false;
                      }),
                  user: user,
                ),
            loading: () => ShimmerLoading.dashboard(),
            error: (e, _) => _ErrorState(message: '$e'),
          ),
          const SizedBox(height: AppSpacing.sp5),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final dynamic user;

  const _HomeHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final nombre = (user?.nombre ?? 'Usuario').split(' ').first;
    final racha = user?.rachaActual ?? 0;
    final monedas = user?.monedas ?? 0;
    final hora = DateTime.now().hour;
    final saludo =
        hora < 12
            ? 'Buenos días'
            : hora < 19
            ? 'Buenas tardes'
            : 'Buenas noches';

    return KerdosHeader(
      bright: true,
      title: '¡Hola, $nombre!',
      subtitle: saludo,
      actions: [
        _Badge(
          icon: Icons.local_fire_department_rounded,
          value: '$racha',
          backgroundColor: AppColors.orange,
        ),
        const SizedBox(width: 8),
        _Badge(
          icon: Icons.monetization_on_rounded,
          value: '$monedas',
          backgroundColor: AppColors.secondary,
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color backgroundColor;

  const _Badge({
    required this.icon,
    required this.value,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            value,
            style: AppTypography.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardData data;
  final AsyncValue<List<Modulo>> modulosAsync;
  final AsyncValue<List<Leccion>>? leccionesAsync;
  final Map<String, bool> progreso;
  final bool isSelectorOpen;
  final String? selectedModuloId;
  final VoidCallback onToggleSelector;
  final ValueChanged<String> onSelectModulo;
  final dynamic user;

  const _DashboardContent({
    required this.data,
    required this.modulosAsync,
    required this.leccionesAsync,
    required this.progreso,
    required this.isSelectorOpen,
    required this.selectedModuloId,
    required this.onToggleSelector,
    required this.onSelectModulo,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final modulo =
        modulosAsync.valueOrNull
            ?.where((m) => m.id == selectedModuloId)
            .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TopPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.sp3),
              _HomeHeader(user: user),
              const SizedBox(height: AppSpacing.sp2),
              _TopicSelectorButton(
                isOpen: isSelectorOpen,
                selectedModuloTitulo: modulo?.titulo,
                onToggle: onToggleSelector,
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child:
                    isSelectorOpen
                        ? Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _TopicGridHorizontal(
                            modulosAsync: modulosAsync,
                            selectedModuloId: selectedModuloId,
                            onSelectModulo: onSelectModulo,
                            progresoData: data.modulos,
                          ),
                        )
                        : const SizedBox(height: AppSpacing.sp4),
              ),
            ],
          ),
        ),
        Container(
          color: AppColors.white,
          child: _PathSection(
            selectedModuloId: selectedModuloId,
            modulo: modulo,
            leccionesAsync: leccionesAsync,
            progreso: progreso,
          ),
        ),
      ],
    );
  }
}

class _TopPanel extends StatelessWidget {
  final Widget child;

  const _TopPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: child,
    );
  }
}

class _TopicSelectorButton extends StatelessWidget {
  final bool isOpen;
  final String? selectedModuloTitulo;
  final VoidCallback onToggle;

  const _TopicSelectorButton({
    required this.isOpen,
    required this.selectedModuloTitulo,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryLight, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.leaf,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOpen ? 'Elige un tema' : 'Tema actual',
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isOpen
                          ? 'Selecciona para cambiar'
                          : (selectedModuloTitulo ?? 'Cargando...'),
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              AnimatedRotation(
                turns: isOpen ? 0.5 : 0,
                duration: 250.ms,
                curve: Curves.easeOutCubic,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    LucideIcons.chevronDown,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 300.ms),
    );
  }
}

class _TopicGridHorizontal extends StatelessWidget {
  final AsyncValue<List<Modulo>> modulosAsync;
  final String? selectedModuloId;
  final ValueChanged<String> onSelectModulo;
  final List<ProgresoModulo> progresoData;

  const _TopicGridHorizontal({
    required this.modulosAsync,
    required this.selectedModuloId,
    required this.onSelectModulo,
    required this.progresoData,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: modulosAsync.when(
        data: (modulos) {
          if (modulos.isEmpty) {
            return Center(
              child: Text(
                'No hay temas disponibles',
                style: TextStyle(color: AppColors.white.withValues(alpha: 0.6)),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: modulos.length,
            itemBuilder: (context, index) {
              final modulo = modulos[index];
              final prog =
                  progresoData
                      .where((p) => p.titulo == modulo.titulo)
                      .firstOrNull;
              final isSelected = modulo.id == selectedModuloId;

              return Padding(
                padding: EdgeInsets.only(
                  right: index < modulos.length - 1 ? 10 : 0,
                ),
                child: _TopicCard(
                  modulo: modulo,
                  progreso: prog?.progreso ?? 0.0,
                  isSelected: isSelected,
                  onTap: () => onSelectModulo(modulo.id),
                ),
              );
            },
          );
        },
        loading:
            () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(
                  3,
                  (_) => Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Shimmer.fromColors(
                      baseColor: Colors.white.withValues(alpha: 0.08),
                      highlightColor: Colors.white.withValues(alpha: 0.16),
                      child: Container(
                        width: 130,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 80,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 100,
                              height: 3,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        error:
            (e, _) => Center(
              child: Text(
                'Error',
                style: TextStyle(color: AppColors.white.withValues(alpha: 0.7)),
              ),
            ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final Modulo modulo;
  final double progreso;
  final bool isSelected;
  final VoidCallback onTap;

  const _TopicCard({
    required this.modulo,
    required this.progreso,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        width: 130,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSelected
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(
                alpha: isSelected ? 0.3 : 0.08,
              ),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color:
                    isSelected
                        ? AppColors.white.withValues(alpha: 0.2)
                        : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _buildIcon(isSelected),
            ),
            const SizedBox(height: 8),
            Text(
              modulo.titulo,
              style: AppTypography.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.white : AppColors.primaryDark,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progreso,
                minHeight: 3,
                backgroundColor:
                    isSelected
                        ? AppColors.white.withValues(alpha: 0.3)
                        : AppColors.primary.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isSelected ? AppColors.white : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(bool active) {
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
    return Icon(
      iconData,
      size: 22,
      color: active ? AppColors.white : AppColors.primary,
    );
  }
}

class _PathSection extends StatelessWidget {
  final String? selectedModuloId;
  final Modulo? modulo;
  final AsyncValue<List<Leccion>>? leccionesAsync;
  final Map<String, bool> progreso;

  const _PathSection({
    required this.selectedModuloId,
    required this.modulo,
    required this.leccionesAsync,
    required this.progreso,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedModuloId == null || modulo == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Text(
          'Selecciona un tema para ver las lecciones',
          style: TextStyle(color: AppColors.neutral400),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child:
          leccionesAsync?.when(
            data: (lecciones) {
              if (lecciones.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No hay lecciones disponibles',
                      style: TextStyle(color: AppColors.neutral400),
                    ),
                  ),
                );
              }

              return LessonPath(
                modulo: modulo!,
                lecciones: lecciones,
                progreso: progreso,
              );
            },
            loading:
                () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: _PathShimmer(),
                ),
            error:
                (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Error al cargar: $e',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
          ) ??
          const SizedBox.shrink(),
    );
  }
}

class _PathShimmer extends StatelessWidget {
  const _PathShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFD1D1D6),
      highlightColor: AppColors.neutral100,
      child: Column(
        children: List.generate(3, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.neutral200,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.neutral200,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;

  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Text(
          'Error al cargar: $message',
          style: AppTypography.textTheme.bodyMedium?.copyWith(
            color: AppColors.error,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
