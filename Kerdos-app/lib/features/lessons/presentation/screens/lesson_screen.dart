import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/lessons/presentation/providers/content_provider.dart';
import 'package:kerdos/features/lessons/presentation/widgets/quiz_option.dart';
import 'package:kerdos/features/shared/widgets/confetti_overlay.dart';
import 'package:kerdos/supabase/supabase_client.dart';

class LessonScreen extends ConsumerStatefulWidget {
  final String leccionId;

  const LessonScreen({super.key, required this.leccionId});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  final Set<String> _answeredQuizIds = {};
  final Set<String> _pendingQuizIds = {};
  final Map<String, int> _selectedAnswers = {};
  final Map<String, bool> _quizResults = {};
  final Set<String> _quizLoading = {};
  bool _isCompleting = false;
  bool _showConfetti = false;

  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageController.addListener(() {
      final p = _pageController.page;
      if (p != null) {
        setState(() => _currentPage = p.round());
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leccionAsync = ref.watch(leccionProvider(widget.leccionId));
    final progresoAsync = ref.watch(progresoProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
          child: Container(
            color: Colors.white,
            child: SafeArea(
              bottom: false,
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.black87,
                            size: 24,
                          ),
                          onPressed: _confirmExit,
                        ),
                      ),
                      Expanded(
                        child: leccionAsync.when(
                          data:
                              (l) => Text(
                                l.titulo,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.textTheme.titleMedium
                                    ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                          loading: () => const Text(
                            'Cargando...',
                            textAlign: TextAlign.center,
                          ),
                          error: (_, __) => const Text(
                            'Error',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 56),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: ConfettiOverlay(
        show: _showConfetti,
        child: leccionAsync.when(
          data: (leccion) {
            final progreso = progresoAsync.valueOrNull ?? {};
            final yaCompletada = progreso[leccion.id] == true;
            final bloques = _parseBloques(leccion.contenidoJson);
            final totalQuizzes = bloques.whereType<QuizBlock>().length;
            final allValidated = _answeredQuizIds.length >= totalQuizzes;

            if (bloques.isEmpty) {
              return const Center(
                child: Text('Esta lección no tiene contenido'),
              );
            }

            return Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: bloques.length,
                  itemBuilder: (context, index) {
                    final bloque = bloques[index];
                    final isActive = index == _currentPage;
                    return _PageContent(
                      bloque: bloque,
                      index: index,
                      isActive: isActive,
                      totalQuizzes: totalQuizzes,
                      answeredQuizIds: _answeredQuizIds,
                      pendingQuizIds: _pendingQuizIds,
                      selectedAnswers: _selectedAnswers,
                      quizResults: _quizResults,
                      quizLoading: _quizLoading,
                      onSelectOption: _onSelectOption,
                      onSubmitAnswer: _onSubmitAnswer,
                    );
                  },
                ),
                // ── Top blur layers ──
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 60,
                  child: IgnorePointer(
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 20,
                  left: 0,
                  right: 0,
                  height: 80,
                  child: IgnorePointer(
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.04),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 55,
                  left: 0,
                  right: 0,
                  height: 85,
                  child: IgnorePointer(
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.02),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // ── Bottom blur layers ──
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 60,
                  child: IgnorePointer(
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 0,
                  right: 0,
                  height: 80,
                  child: IgnorePointer(
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.04),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 55,
                  left: 0,
                  right: 0,
                  height: 85,
                  child: IgnorePointer(
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.02),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (yaCompletada)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildCompletedBanner(),
                  )
                else if (totalQuizzes > 0 && allValidated)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildCompleteButton(),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Error al cargar la lección: $e',
                    textAlign: TextAlign.center,
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              '¿Salir de la lección?',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            content: const Text('Perderás tu progreso en esta lección.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Salir', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
    if (shouldExit == true && mounted) {
      context.pop();
    }
  }

  Widget _buildCompletedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade600, size: 22),
          const SizedBox(width: 8),
          Text(
            'Lección completada',
            style: AppTypography.textTheme.titleSmall?.copyWith(
              color: Colors.green.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: _KerdosCompleteButton(
          isLoading: _isCompleting,
          onPressed: _isCompleting ? null : _completarLeccion,
        ),
      ),
    );
  }

  void _onSelectOption(String quizId, int answerIndex) {
    setState(() {
      _selectedAnswers[quizId] = answerIndex;
      _pendingQuizIds.add(quizId);
    });
  }

  void _onSubmitAnswer(String quizId, int answerIndex) {
    _handleQuizAnswer(quizId, answerIndex, widget.leccionId);
  }

  Future<void> _handleQuizAnswer(
    String quizId,
    int answerIndex,
    String leccionId,
  ) async {
    setState(() {
      _selectedAnswers[quizId] = answerIndex;
      _quizLoading.add(quizId);
      _pendingQuizIds.remove(quizId);
    });

    try {
      final result = await supabase.functions.invoke(
        'validate-quiz',
        body: {
          'quizId': quizId,
          'leccionId': leccionId,
          'answerIndex': answerIndex,
        },
      );

      final data = result.data as Map<String, dynamic>;
      final correcta = data['correcta'] as bool;
      setState(() {
        _quizResults[quizId] = correcta;
        _answeredQuizIds.add(quizId);
        _quizLoading.remove(quizId);
      });
    } catch (e) {
      setState(() {
        _quizLoading.remove(quizId);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al validar respuesta: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _completarLeccion() async {
    setState(() => _isCompleting = true);
    try {
      final result = await supabase.functions.invoke(
        'complete-lesson',
        body: {'leccionId': widget.leccionId},
      );

      final data = result.data as Map<String, dynamic>;
      if (data['error'] != null) {
        throw Exception(data['error']);
      }

      final nuevosLogros =
          (data['nuevosLogros'] as List?)?.cast<String>() ?? [];

      ref.invalidate(progresoProvider);
      ref.invalidate(dashboardDataProvider);
      ref.invalidate(logrosProvider);

      if (mounted) {
        setState(() => _showConfetti = true);
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          setState(() => _showConfetti = false);

          if (nuevosLogros.isNotEmpty) {
            await _mostrarNuevosLogros(nuevosLogros);
          }

          if (mounted) context.pop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  Future<void> _mostrarNuevosLogros(List<String> logroIds) async {
    final logros = await ref.read(logrosProvider.future);
    final desbloqueados = logros.where((l) => logroIds.contains(l.id)).toList();

    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  desbloqueados.length == 1
                      ? '¡Logro desbloqueado!'
                      : '¡${desbloqueados.length} logros desbloqueados!',
                  style: AppTypography.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                ...desbloqueados.map(
                  (l) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(l.iconData, size: 24, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.titulo,
                                style: AppTypography.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                l.descripcion,
                                style: AppTypography.textTheme.bodySmall
                                    ?.copyWith(color: AppColors.neutral400),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      '¡Genial!',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  List<dynamic> _parseBloques(dynamic contenidoJson) {
    if (contenidoJson is List) {
      return _parseBloqueList(contenidoJson);
    }

    if (contenidoJson is! Map<String, dynamic>) return [];

    final raw = contenidoJson['contenido_json'];
    if (raw is List) {
      return _parseBloqueList(raw);
    }

    final bloques = <dynamic>[];
    final parrafos = contenidoJson['parrafos'] as List?;
    if (parrafos != null) {
      for (final p in parrafos) {
        if (p is Map<String, dynamic>) {
          bloques.add(
            TextBlock(
              texto: p['texto'] as String? ?? '',
              audioTimestampMs: p['audio_timestamp_ms'] as int?,
            ),
          );
        }
      }
    }
    final quiz = contenidoJson['quiz'] as Map<String, dynamic>?;
    if (quiz != null) {
      bloques.add(_parseQuizBlock(quiz));
    }
    return bloques;
  }

  List<dynamic> _parseBloqueList(List<dynamic> items) {
    return items.map((item) {
      if (item is Map<String, dynamic>) {
        if (item.containsKey('quiz')) {
          final q = item['quiz'] as Map<String, dynamic>;
          return _parseQuizBlock(q);
        }
        return TextBlock(
          texto: item['texto'] as String? ?? '',
          audioTimestampMs: item['audio_timestamp_ms'] as int?,
        );
      }
      return TextBlock(texto: '$item');
    }).toList();
  }

  QuizBlock _parseQuizBlock(Map<String, dynamic> q) {
    return QuizBlock(
      id: q['id'] as String? ?? '',
      pregunta: q['pregunta'] as String? ?? '',
      opciones: (q['opciones'] as List?)?.cast<String>() ?? [],
      explicacion: q['explicacion'] as String? ?? '',
    );
  }
}

class TextBlock {
  final String texto;
  final int? audioTimestampMs;
  TextBlock({required this.texto, this.audioTimestampMs});
}

class QuizBlock {
  final String id;
  final String pregunta;
  final List<String> opciones;
  final String explicacion;
  QuizBlock({
    required this.id,
    required this.pregunta,
    required this.opciones,
    required this.explicacion,
  });
}

class _PageContent extends StatelessWidget {
  final dynamic bloque;
  final int index;
  final bool isActive;
  final int totalQuizzes;
  final Set<String> answeredQuizIds;
  final Set<String> pendingQuizIds;
  final Map<String, int> selectedAnswers;
  final Map<String, bool> quizResults;
  final Set<String> quizLoading;
  final void Function(String quizId, int answerIndex) onSelectOption;
  final void Function(String quizId, int answerIndex) onSubmitAnswer;

  const _PageContent({
    required this.bloque,
    required this.index,
    required this.isActive,
    required this.totalQuizzes,
    required this.answeredQuizIds,
    required this.pendingQuizIds,
    required this.selectedAnswers,
    required this.quizResults,
    required this.quizLoading,
    required this.onSelectOption,
    required this.onSubmitAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Container(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (bloque is TextBlock)
                    _buildTextBlock(bloque as TextBlock)
                  else if (bloque is QuizBlock)
                    _buildQuizBlock(bloque as QuizBlock),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextBlock(TextBlock bloque) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          bloque.texto,
          textAlign: TextAlign.center,
          style: AppTypography.textTheme.bodyLarge?.copyWith(
            height: 1.7,
            color: Colors.black87,
            fontSize: 19,
          ),
        ),
        if (bloque.audioTimestampMs != null) ...[
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.play_circle_filled,
                    color: Colors.black54,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Escuchar',
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuizBlock(QuizBlock bloque) {
    final isLoading = quizLoading.contains(bloque.id);
    final isAnswered = answeredQuizIds.contains(bloque.id);
    final isPending = pendingQuizIds.contains(bloque.id);
    final isCorrect = quizResults[bloque.id];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            Icon(Icons.assignment_outlined, color: AppColors.primary, size: 32),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Pregunta',
                style: AppTypography.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          bloque.pregunta,
          textAlign: TextAlign.center,
          style: AppTypography.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.4,
            color: Colors.black,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 20),
        ...bloque.opciones.asMap().entries.map((entry) {
          final idx = entry.key;
          final opcion = entry.value;

          QuizOptionState state;
          if (isLoading && selectedAnswers[bloque.id] == idx) {
            state = QuizOptionState.loading;
          } else if (isAnswered &&
              isCorrect == true &&
              selectedAnswers[bloque.id] == idx) {
            state = QuizOptionState.correct;
          } else if (isAnswered &&
              isCorrect == false &&
              selectedAnswers[bloque.id] == idx) {
            state = QuizOptionState.incorrect;
          } else if (isPending && selectedAnswers[bloque.id] == idx) {
            state = QuizOptionState.selected;
          } else {
            state = QuizOptionState.idle;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: QuizOption(
              text: opcion,
              index: idx,
              state: state,
              onTap:
                  (isLoading || isAnswered)
                      ? null
                      : () => onSelectOption(bloque.id, idx),
            ),
          );
        }),
        if (isPending && !isLoading)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: GestureDetector(
                onTap:
                    () =>
                        onSubmitAnswer(bloque.id, selectedAnswers[bloque.id]!),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: AppColors.primary,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Enviar respuesta',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (isLoading && isPending)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        if (isAnswered) ...[
          const SizedBox(height: 8),
          Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color:
                      isCorrect == true
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color:
                        isCorrect == true
                            ? const Color(0xFF4CAF50).withValues(alpha: 0.3)
                            : const Color(0xFFF5A623).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isCorrect == true
                          ? Icons.lightbulb_rounded
                          : Icons.info_outline_rounded,
                      color:
                          isCorrect == true
                              ? const Color(0xFF4CAF50)
                              : const Color(0xFFF5A623),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        bloque.explicacion,
                        style: AppTypography.textTheme.bodySmall?.copyWith(
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              )
              .animate()
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.1, end: 0, duration: 300.ms),
        ],
      ],
    );
  }
}

class _KerdosCompleteButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback? onPressed;

  const _KerdosCompleteButton({required this.isLoading, this.onPressed});

  @override
  State<_KerdosCompleteButton> createState() => _KerdosCompleteButtonState();
}

class _KerdosCompleteButtonState extends State<_KerdosCompleteButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnim = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, _) {
        final scale = 1.0 + (_pulseAnim.value * 0.03);
        return Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTap: widget.onPressed,
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child:
                    widget.isLoading
                        ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                        : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Completar lección',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
              ),
            ),
          ),
        );
      },
    );
  }
}
