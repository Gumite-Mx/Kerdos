import 'package:flutter/material.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';

enum QuizOptionState { idle, selected, correct, incorrect, loading }

class QuizOption extends StatefulWidget {
  final String text;
  final int index;
  final QuizOptionState state;
  final VoidCallback? onTap;

  const QuizOption({
    super.key,
    required this.text,
    required this.index,
    this.state = QuizOptionState.idle,
    this.onTap,
  });

  @override
  State<QuizOption> createState() => _QuizOptionState();
}

class _QuizOptionState extends State<QuizOption>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void didUpdateWidget(QuizOption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == QuizOptionState.incorrect &&
        oldWidget.state != QuizOptionState.incorrect) {
      _shakeController.reset();
      _shakeController.forward();
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = ['A', 'B', 'C', 'D'];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedBuilder(
        animation: _shakeAnim,
        builder: (context, _) {
          return Transform.translate(
            offset: Offset(
              widget.state == QuizOptionState.incorrect
                  ? _shakeOffset(_shakeAnim.value)
                  : 0,
              0,
            ),
            child: GestureDetector(
              onTap: widget.state == QuizOptionState.idle ? widget.onTap : null,
              behavior: HitTestBehavior.opaque,
              child: _buildContent(labels),
            ),
          );
        },
      ),
    );
  }

  double _shakeOffset(double t) {
    return 8 * (t < 0.5 ? 1 - 4 * t * t : 4 * (t - 1) * (t - 1) - 1);
  }

  Widget _buildContent(List<String> labels) {
    final isSelected = widget.state == QuizOptionState.selected;
    final isCorrect = widget.state == QuizOptionState.correct;
    final isIncorrect = widget.state == QuizOptionState.incorrect;
    final isLoading = widget.state == QuizOptionState.loading;

    Color bgColor;
    Color borderColor;
    Color labelBg;
    Color labelText;
    Color textColor;

    if (isCorrect) {
      bgColor = const Color(0xFFE8F5E9);
      borderColor = const Color(0xFF4CAF50);
      labelBg = const Color(0xFF4CAF50);
      labelText = Colors.white;
      textColor = const Color(0xFF2E7D32);
    } else if (isIncorrect) {
      bgColor = const Color(0xFFFFEBEE);
      borderColor = const Color(0xFFEF5350);
      labelBg = const Color(0xFFEF5350);
      labelText = Colors.white;
      textColor = const Color(0xFFC62828);
    } else if (isSelected) {
      bgColor = AppColors.primary.withValues(alpha: 0.08);
      borderColor = AppColors.primary;
      labelBg = AppColors.primary;
      labelText = Colors.white;
      textColor = AppColors.primary;
    } else {
      bgColor = AppColors.neutral50;
      borderColor = AppColors.neutral200;
      labelBg = AppColors.neutral200;
      labelText = AppColors.neutral600;
      textColor = AppColors.neutral800;
    }

    final label = labels.length > widget.index ? labels[widget.index] : '?';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: isSelected || isCorrect || isIncorrect ? 2 : 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color:
                  isCorrect || isIncorrect || isSelected
                      ? labelBg
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color:
                    isCorrect || isIncorrect || isSelected
                        ? Colors.transparent
                        : AppColors.neutral200,
                width: 1.5,
              ),
            ),
            child: Center(
              child:
                  isCorrect
                      ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 20,
                      )
                      : isIncorrect
                      ? const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      )
                      : Text(
                        label,
                        style: AppTypography.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: labelText,
                        ),
                      ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              widget.text,
              style: AppTypography.textTheme.bodyMedium?.copyWith(
                color: textColor,
                fontWeight:
                    isSelected || isCorrect || isIncorrect
                        ? FontWeight.w600
                        : FontWeight.w400,
                height: 1.3,
              ),
            ),
          ),
          if (isLoading)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
        ],
      ),
    );
  }
}
