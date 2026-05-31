import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

class Entrance {
  Entrance._();

  static List<Effect> fadeSlide() => const [
    FadeEffect(begin: 0, end: 1, duration: Duration(milliseconds: 400)),
    SlideEffect(
      begin: Offset(0, 16),
      end: Offset.zero,
      duration: Duration(milliseconds: 400),
    ),
  ];

  static List<Effect> fadeIn() => const [
    FadeEffect(begin: 0, end: 1, duration: Duration(milliseconds: 300)),
  ];

  static List<Effect> scaleIn() => const [
    ScaleEffect(
      begin: Offset(0.9, 0.9),
      end: Offset.zero,
      duration: Duration(milliseconds: 400),
    ),
    FadeEffect(begin: 0, end: 1, duration: Duration(milliseconds: 300)),
  ];
}
