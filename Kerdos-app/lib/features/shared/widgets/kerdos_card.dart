import 'package:flutter/material.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_spacing.dart';

class KerdosCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? height;
  final VoidCallback? onTap;
  final Color? gradientStart;
  final Color? gradientEnd;
  final double borderRadius;

  const KerdosCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.height,
    this.onTap,
    this.gradientStart,
    this.gradientEnd,
    this.borderRadius = 20,
  });

  const KerdosCard.hero({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.height,
    this.onTap,
    this.borderRadius = 20,
  }) : gradientStart = AppColors.primaryLight,
       gradientEnd = AppColors.primary;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      height: height,
      padding: padding ?? const EdgeInsets.all(AppSpacing.sp4),
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: gradientStart == null ? AppColors.white : null,
        gradient:
            gradientStart != null && gradientEnd != null
                ? LinearGradient(
                  colors: [gradientStart!, gradientEnd!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.neutral900.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.neutral900.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: AppColors.primary.withValues(alpha: 0.08),
          highlightColor: AppColors.primary.withValues(alpha: 0.04),
          child: card,
        ),
      );
    }

    return card;
  }
}
