import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';
import 'package:kerdos/features/lessons/presentation/providers/content_provider.dart';
import 'package:kerdos/features/lessons/presentation/widgets/quiz_option.dart';
import 'package:kerdos/features/shared/widgets/confetti_overlay.dart';
import 'package:kerdos/features/shared/widgets/kerdos_card.dart';
import 'package:kerdos/supabase/supabase_client.dart';

class LessonScreen extends ConsumerStatefulWidget {
  final String leccionId;

  const LessonScreen({super.key, required this.leccionId});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  final Set<String> _answeredQuizIds = {};
  final Map<String, int> _selectedAnswers = {};
  final Map<String, bool> _quizResults = {};
  final Set<String> _quizLoading = {};
  bool _isCompleting = false;
  bool _showConfetti = false;

  @override
  Widget build(BuildContext context) {
    final leccionAsync = ref.watch(leccionProvider(widget.leccionId));
    final progresoAsync = ref.watch(progresoProvider);

    return Scaffold(
      appBar: AppBar(
        title: leccionAsync.when(
          data:
              (l) => Text(
                l.titulo,
                style: AppTypography.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
          loading: () => const Text('Cargando...'),
          error: (_, __) => const Text('Error'),
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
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

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: bloques.length,
                    itemBuilder: (context, index) {
                      final bloque = bloques[index];
                      if (bloque is TextBlock) {
                        return _TextBlockWidget(
                          bloque: bloque,
                          isFirst: index == 0,
                          index: index,
                        );
                      } else if (bloque is QuizBlock) {
                        final isLoading = _quizLoading.contains(bloque.id);
                        final isAnswered = _answeredQuizIds.contains(bloque.id);
                        final isCorrect = _quizResults[bloque.id];
                        return _QuizBlockWidget(
                          bloque: bloque,
                          selectedAnswer: _selectedAnswers[bloque.id],
                          isAnswered: isAnswered,
                          isCorrect: isCorrect,
                          isLoading: isLoading,
                          index: index,
                          onAnswer: (answerIndex) {
                            _handleQuizAnswer(
                              bloque.id,
                              answerIndex,
                              widget.leccionId,
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                _buildBottomBar(yaCompletada, totalQuizzes, allValidated),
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

  Widget _buildBottomBar(
    bool yaCompletada,
    int totalQuizzes,
    bool allValidated,
  ) {
    if (yaCompletada) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          border: Border(
            top: BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Text(
              'Lección completada',
              style: AppTypography.textTheme.titleSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (totalQuizzes > 0 && allValidated) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.neutral100)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: _KerdosCompleteButton(
            isLoading: _isCompleting,
            onPressed: _isCompleting ? null : _completarLeccion,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _handleQuizAnswer(
    String quizId,
    int answerIndex,
    String leccionId,
  ) async {
    setState(() {
      _selectedAnswers[quizId] = answerIndex;
      _quizLoading.add(quizId);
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

      ref.invalidate(progresoProvider);
      ref.invalidate(dashboardDataProvider);

      if (mounted) {
        setState(() => _showConfetti = true);
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          setState(() => _showConfetti = false);
          context.pop();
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

  List<dynamic> _parseBloques(Map<String, dynamic> contenidoJson) {
    final raw = contenidoJson['contenido_json'];
    if (raw is List) {
      return raw.map((item) {
        if (item is Map<String, dynamic>) {
          if (item.containsKey('quiz')) {
            final q = item['quiz'] as Map<String, dynamic>;
            return QuizBlock(
              id: q['id'] as String? ?? '',
              pregunta: q['pregunta'] as String? ?? '',
              opciones: (q['opciones'] as List?)?.cast<String>() ?? [],
              explicacion: q['explicacion'] as String? ?? '',
            );
          }
          return TextBlock(
            texto: item['texto'] as String? ?? '',
            audioTimestampMs: item['audio_timestamp_ms'] as int?,
          );
        }
        return TextBlock(texto: '$item');
      }).toList();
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
      bloques.add(
        QuizBlock(
          id: quiz['id'] as String? ?? '',
          pregunta: quiz['pregunta'] as String? ?? '',
          opciones: (quiz['opciones'] as List?)?.cast<String>() ?? [],
          explicacion: quiz['explicacion'] as String? ?? '',
        ),
      );
    }
    return bloques;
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

class _TextBlockWidget extends StatelessWidget {
  final TextBlock bloque;
  final bool isFirst;
  final int index;

  const _TextBlockWidget({
    required this.bloque,
    this.isFirst = false,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: isFirst ? 0 : 16),
      child: KerdosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bloque.texto,
                  style: AppTypography.textTheme.bodyLarge?.copyWith(
                    height: 1.7,
                    color: AppColors.neutral800,
                  ),
                ),
                if (bloque.audioTimestampMs != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.play_circle_filled,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Escuchar',
                            style: AppTypography.textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
          .animate()
          .fadeIn(duration: 400.ms, delay: (index * 80).ms)
          .slideY(
            begin: 0.05,
            end: 0,
            duration: 400.ms,
            delay: (index * 80).ms,
          ),
    );
  }
}

class _QuizBlockWidget extends StatelessWidget {
  final QuizBlock bloque;
  final int? selectedAnswer;
  final bool isAnswered;
  final bool? isCorrect;
  final bool isLoading;
  final int index;
  final ValueChanged<int> onAnswer;

  const _QuizBlockWidget({
    required this.bloque,
    required this.selectedAnswer,
    required this.isAnswered,
    this.isCorrect,
    this.isLoading = false,
    required this.index,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: KerdosCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Pregunta',
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: AppColors.secondaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  bloque.pregunta,
                  style: AppTypography.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ...bloque.opciones.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final opcion = entry.value;

                  QuizOptionState state;
                  if (isLoading && selectedAnswer == idx) {
                    state = QuizOptionState.loading;
                  } else if (isAnswered &&
                      isCorrect == true &&
                      selectedAnswer == idx) {
                    state = QuizOptionState.correct;
                  } else if (isAnswered &&
                      isCorrect == false &&
                      selectedAnswer == idx) {
                    state = QuizOptionState.incorrect;
                  } else if (selectedAnswer == idx) {
                    state = QuizOptionState.selected;
                  } else {
                    state = QuizOptionState.idle;
                  }

                  return QuizOption(
                    text: opcion,
                    index: idx,
                    state: state,
                    onTap: () => onAnswer(idx),
                  );
                }),
                if (isAnswered) ...[
                  const SizedBox(height: 14),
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
                                    ? const Color(
                                      0xFF4CAF50,
                                    ).withValues(alpha: 0.3)
                                    : AppColors.secondary.withValues(
                                      alpha: 0.3,
                                    ),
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
                                      : AppColors.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                bloque.explicacion,
                                style: AppTypography.textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.neutral600,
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
            ),
          )
          .animate()
          .fadeIn(duration: 400.ms, delay: (index * 80).ms)
          .slideY(
            begin: 0.05,
            end: 0,
            duration: 400.ms,
            delay: (index * 80).ms,
          ),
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
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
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
