import 'package:flutter/material.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';

enum NodeState { locked, available, completed }

class PathNode extends StatefulWidget {
  final String title;
  final String subtitle;
  final NodeState state;
  final bool isLast;
  final Color accentColor;
  final VoidCallback? onTap;

  const PathNode({
    super.key,
    required this.title,
    required this.subtitle,
    required this.state,
    this.isLast = false,
    this.accentColor = AppColors.primary,
    this.onTap,
  });

  @override
  State<PathNode> createState() => _PathNodeState();
}

class _PathNodeState extends State<PathNode>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnim = CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _playBounce() {
    _bounceController.forward().then((_) => _bounceController.reverse());
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = widget.state == NodeState.available;
    final isCompleted = widget.state == NodeState.completed;

    return IntrinsicHeight(
      child: GestureDetector(
        onTapDown:
            isAvailable ? (_) => setState(() => _isPressed = true) : null,
        onTapUp:
            isAvailable
                ? (_) {
                  setState(() => _isPressed = false);
                  _playBounce();
                  widget.onTap?.call();
                }
                : null,
        onTapCancel:
            isAvailable ? () => setState(() => _isPressed = false) : null,
        child: AnimatedBuilder(
          animation: _bounceAnim,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 + (_bounceAnim.value * 0.04),
              child: child,
            );
          },
          child: AnimatedScale(
            scale: _isPressed ? 0.97 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildRow(context, isAvailable, isCompleted),
                  if (!widget.isLast) _buildConnector(isCompleted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, bool isAvailable, bool isCompleted) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: Material(
                color: _nodeColor(isAvailable, isCompleted),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color:
                        isAvailable
                            ? widget.accentColor.withValues(alpha: 0.4)
                            : Colors.transparent,
                    width: 2,
                  ),
                ),
                elevation: isAvailable ? 4 : 0,
                shadowColor:
                    isAvailable
                        ? widget.accentColor.withValues(alpha: 0.3)
                        : Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: widget.onTap,
                  child: Center(child: _nodeIcon(isAvailable, isCompleted)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    isAvailable
                        ? widget.accentColor.withValues(alpha: 0.15)
                        : AppColors.neutral200,
              ),
              boxShadow:
                  isAvailable
                      ? [
                        BoxShadow(
                          color: widget.accentColor.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                      : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title,
                        style: AppTypography.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              isCompleted
                                  ? AppColors.neutral400
                                  : AppColors.neutral800,
                          decoration:
                              isCompleted ? TextDecoration.lineThrough : null,
                          decorationColor: AppColors.neutral400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: AppTypography.textTheme.bodySmall?.copyWith(
                          color: AppColors.neutral400,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildActionButton(isAvailable, isCompleted),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(bool isAvailable, bool isCompleted) {
    if (isCompleted) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 18,
          color: AppColors.success,
        ),
      );
    }
    if (isAvailable) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              widget.accentColor,
              widget.accentColor.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: widget.accentColor.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(
          Icons.play_arrow_rounded,
          size: 20,
          color: Colors.white,
        ),
      );
    }
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.neutral200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.lock_rounded,
        size: 16,
        color: AppColors.neutral400,
      ),
    );
  }

  Widget _buildConnector(bool completed) {
    return SizedBox(
      width: 44,
      height: 40,
      child: CustomPaint(
        painter: _PathConnectorPainter(
          color:
              completed
                  ? AppColors.success
                  : AppColors.neutral200.withValues(alpha: 0.7),
          completed: completed,
        ),
      ),
    );
  }

  Color _nodeColor(bool isAvailable, bool isCompleted) {
    if (isCompleted) {
      return AppColors.success.withValues(alpha: 0.15);
    }
    if (isAvailable) {
      return AppColors.white;
    }
    return AppColors.neutral200.withValues(alpha: 0.5);
  }

  Widget _nodeIcon(bool isAvailable, bool isCompleted) {
    if (isCompleted) {
      return const Icon(
        Icons.check_circle_rounded,
        size: 22,
        color: AppColors.success,
      );
    }
    if (isAvailable) {
      return Icon(Icons.circle_rounded, size: 12, color: widget.accentColor);
    }
    return const Icon(
      Icons.lock_rounded,
      size: 16,
      color: AppColors.neutral400,
    );
  }
}

class _PathConnectorPainter extends CustomPainter {
  final Color color;
  final bool completed;

  _PathConnectorPainter({required this.color, required this.completed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;

    if (completed) {
      paint.style = PaintingStyle.fill;
      final circlePaint =
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round;

      final path =
          Path()
            ..moveTo(size.width / 2, 0)
            ..cubicTo(
              size.width / 2 + 8,
              size.height * 0.25,
              size.width / 2 - 8,
              size.height * 0.75,
              size.width / 2,
              size.height,
            );
      canvas.drawPath(path, circlePaint);

      final dotPaint =
          Paint()
            ..color = color
            ..style = PaintingStyle.fill;
      for (double y = 0; y <= size.height; y += size.height / 3) {
        canvas.drawCircle(Offset(size.width / 2, y), 2, dotPaint);
      }
    } else {
      final path =
          Path()
            ..moveTo(size.width / 2, 0)
            ..cubicTo(
              size.width / 2 + 10,
              size.height * 0.25,
              size.width / 2 - 10,
              size.height * 0.75,
              size.width / 2,
              size.height,
            );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PathConnectorPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.completed != completed;
}
