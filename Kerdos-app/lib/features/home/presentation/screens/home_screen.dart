import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import 'package:kerdos/features/shared/widgets/kerdos_tab_scaffold.dart';
import 'package:kerdos/features/shared/widgets/shared_tab_header.dart';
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

  Future<void> _onRefresh() async {
    final authNotifier = ref.read(authNotifierProvider.notifier);
    await authNotifier.refreshUser();
    ref.invalidate(dashboardDataProvider);
    ref.invalidate(modulosProvider);
    ref.invalidate(progresoProvider);
    await Future.wait([
      ref.read(dashboardDataProvider.future),
      ref.read(modulosProvider.future),
      ref.read(progresoProvider.future),
    ]);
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
    final modulosConLeccionesAsync = ref.watch(modulosConLeccionesProvider);

    final leccionesAsync =
        _selectedModuloId != null
            ? ref.watch(leccionesPorModuloProvider(_selectedModuloId!))
            : null;
    final progresoAsync = ref.watch(progresoProvider);

    return KerdosTabScaffold(
      bodyPadding: EdgeInsets.zero,
      onRefresh: _onRefresh,
      refreshBackgroundColor: AppColors.neutral900,
      refreshForegroundColor: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          dashboardAsync.when(
            data:
                (data) => _DashboardContent(
                  data: data,
                  modulosConLeccionesAsync: modulosConLeccionesAsync,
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

class _HeaderBadge extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _HeaderBadge({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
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
  final AsyncValue<List<(Modulo, List<Leccion>)>> modulosConLeccionesAsync;
  final AsyncValue<List<Leccion>>? leccionesAsync;
  final Map<String, bool> progreso;
  final bool isSelectorOpen;
  final String? selectedModuloId;
  final VoidCallback onToggleSelector;
  final ValueChanged<String> onSelectModulo;
  final dynamic user;

  const _DashboardContent({
    required this.data,
    required this.modulosConLeccionesAsync,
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
        modulosConLeccionesAsync.valueOrNull
            ?.map((t) => t.$1)
            .where((m) => m.id == selectedModuloId)
            .firstOrNull;

    final nombre = (user?.nombre ?? 'Usuario').split(' ').first;
    final racha = (user?.rachaActual ?? data.rachaActual) as int;
    final monedas = user?.monedas ?? 0;
    final hora = DateTime.now().hour;
    final saludo =
        hora < 12
            ? 'Buenos días'
            : hora < 19
            ? 'Buenas tardes'
            : 'Buenas noches';

    final rachaText = _streakDescription(racha, data.ultimaFechaActividad);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SharedTabHeader(
          title: '¡Hola, $nombre!',
          subtitle: racha > 0 ? '$saludo · $rachaText' : saludo,
          actions: [
            _HeaderBadge(
              icon: Icons.local_fire_department_rounded,
              value: '$racha',
              color: AppColors.orange,
            ),
            const SizedBox(width: 8),
            _HeaderBadge(
              icon: Icons.monetization_on_rounded,
              value: '$monedas',
              color: AppColors.secondary,
            ),
          ],
          bottom: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                            modulosConLeccionesAsync: modulosConLeccionesAsync,
                            selectedModuloId: selectedModuloId,
                            onSelectModulo: onSelectModulo,
                            progreso: progreso,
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
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOpen ? 'Elige un tema' : 'Tema actual',
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColors.neutral400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isOpen
                          ? 'Selecciona para cambiar'
                          : (selectedModuloTitulo ?? 'Cargando...'),
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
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
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    LucideIcons.chevronDown,
                    size: 18,
                    color: AppColors.primaryDark,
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

Leccion? _siguienteLeccion(
  List<Leccion> lecciones,
  Map<String, bool> progreso,
) {
  for (int i = 0; i < lecciones.length; i++) {
    final l = lecciones[i];
    if (progreso[l.id] == true) continue;
    if (i == 0 || progreso[lecciones[i - 1].id] == true) return l;
  }
  return null;
}

class _TopicGridHorizontal extends StatelessWidget {
  final AsyncValue<List<(Modulo, List<Leccion>)>> modulosConLeccionesAsync;
  final String? selectedModuloId;
  final ValueChanged<String> onSelectModulo;
  final Map<String, bool> progreso;

  const _TopicGridHorizontal({
    required this.modulosConLeccionesAsync,
    required this.selectedModuloId,
    required this.onSelectModulo,
    required this.progreso,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: Stack(
        children: [
          modulosConLeccionesAsync.when(
            data: (modulosConLecciones) {
              if (modulosConLecciones.isEmpty) {
                return Center(
                  child: Text(
                    'No hay temas disponibles',
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.6),
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: modulosConLecciones.length,
                itemBuilder: (context, index) {
                  final (modulo, lecciones) = modulosConLecciones[index];
                  final isSelected = modulo.id == selectedModuloId;
                  final sigLeccion = _siguienteLeccion(lecciones, progreso);
                  final duracionMin =
                      sigLeccion != null
                          ? (sigLeccion.duracionSeg / 60).ceil()
                          : 0;

                  return Padding(
                        padding: EdgeInsets.only(
                          right:
                              index < modulosConLecciones.length - 1 ? 12 : 0,
                        ),
                        child: _TopicCard(
                          modulo: modulo,
                          isSelected: isSelected,
                          duracionMin: duracionMin,
                          sigLeccionId: sigLeccion?.id,
                          onTap: () => onSelectModulo(modulo.id),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 300.ms, delay: (index * 60).ms)
                      .slideX(
                        begin: 0.15,
                        end: 0,
                        duration: 300.ms,
                        delay: (index * 60).ms,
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
                        padding: const EdgeInsets.only(right: 12),
                        child: Shimmer.fromColors(
                          baseColor: Colors.white.withValues(alpha: 0.08),
                          highlightColor: Colors.white.withValues(alpha: 0.16),
                          child: Container(
                            width: 160,
                            height: 130,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 100,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: 60,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: 80,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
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
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                width: 24,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.forest, Colors.transparent],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                width: 24,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, AppColors.forest],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final Modulo modulo;
  final bool isSelected;
  final int duracionMin;
  final String? sigLeccionId;
  final VoidCallback onTap;

  const _TopicCard({
    required this.modulo,
    required this.isSelected,
    required this.duracionMin,
    required this.sigLeccionId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isSelected ? AppColors.white : AppColors.primaryDark;
    final pillBg =
        isSelected
            ? AppColors.white.withValues(alpha: 0.2)
            : AppColors.primary.withValues(alpha: 0.1);
    final pillTextColor = isSelected ? AppColors.white : AppColors.primaryDark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        width: 160,
        height: 150,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(20),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              modulo.titulo,
              style: AppTypography.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: titleColor,
                height: 1.3,
              ),
              textAlign: TextAlign.left,
            ),
            const Spacer(),
            const SizedBox(height: 12),
            SizedBox(
              height: 32,
              child: GestureDetector(
                onTap:
                    sigLeccionId != null
                        ? () => context.push('/leccion/$sigLeccionId')
                        : null,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 32,
                      padding: const EdgeInsets.only(left: 12, right: 28),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$duracionMin min',
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: pillTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Positioned(
                      right: -4,
                      top: 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.burgundy,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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

String _streakDescription(int racha, DateTime? ultimaFecha) {
  if (racha == 0) return 'Sin racha';
  if (racha == 1) return '1 día seguido';
  return '$racha días seguidos';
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
