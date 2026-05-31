import 'package:flutter/material.dart';

class AppCurves {
  AppCurves._();

  static const spring = Curves.easeOutBack;
  static const springBounce = ElasticOutCurve(0.8);
  static const smooth = Curves.easeInOutCubic;
  static const sharp = Curves.easeOutCubic;
  static const bouncy = Curves.fastLinearToSlowEaseIn;

  static Curve get scaleTap => Curves.easeOut;
  static Curve get fadeIn => Curves.easeIn;
  static Curve get shake => Curves.linear;
}
