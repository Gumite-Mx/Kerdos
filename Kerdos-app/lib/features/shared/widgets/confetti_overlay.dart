import 'dart:math';
import 'package:flutter/material.dart';
import 'package:kerdos/app/theme/app_colors.dart';

class ConfettiOverlay extends StatefulWidget {
  final bool show;
  final Widget child;

  const ConfettiOverlay({super.key, required this.show, required this.child});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<_ConfettiParticle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _particles = [];
    _controller.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.show && !oldWidget.show) {
      _particles = List.generate(40, (_) => _ConfettiParticle._random(_random));
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_controller.isAnimating)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ConfettiPainter(
                  particles: _particles,
                  progress: _controller.value,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ConfettiParticle {
  final double x;
  final double yStart;
  final double yEnd;
  final double size;
  final Color color;
  final double rotation;
  final double rotationSpeed;
  final double delay;

  _ConfettiParticle({
    required this.x,
    required this.yStart,
    required this.yEnd,
    required this.size,
    required this.color,
    required this.rotation,
    required this.rotationSpeed,
    required this.delay,
  });

  factory _ConfettiParticle._random(Random r) {
    const colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.orange,
      AppColors.wine,
      AppColors.primaryLight,
      Color(0xFF66BB6A),
    ];
    return _ConfettiParticle(
      x: r.nextDouble(),
      yStart: r.nextDouble() * -0.3,
      yEnd: 0.7 + r.nextDouble() * 0.3,
      size: 6 + r.nextDouble() * 8,
      color: colors[r.nextInt(colors.length)],
      rotation: r.nextDouble() * 6.28,
      rotationSpeed: 2 + r.nextDouble() * 4,
      delay: r.nextDouble() * 0.5,
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = ((progress - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final x = p.x * size.width;
      final y = (p.yStart + (p.yEnd - p.yStart) * t) * size.height;
      final opacity = t < 0.8 ? 1.0 : (1.0 - (t - 0.8) / 0.2);
      final rotation = p.rotation + t * p.rotationSpeed;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);

      final paint =
          Paint()
            ..color = p.color.withValues(alpha: opacity)
            ..style = PaintingStyle.fill;

      final half = p.size / 2;
      canvas.drawRect(Rect.fromLTWH(-half, -half, p.size, p.size * 0.6), paint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
