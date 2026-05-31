import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_spacing.dart';

class ShimmerLoading {
  ShimmerLoading._();

  static Widget card({double height = 100}) => _shimmer(
    Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
    ),
  );

  static Widget text({int lines = 3, double spacing = 12}) => _shimmer(
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(lines, (i) {
        final width = i == lines - 1 ? 0.6 : 1.0;
        return Padding(
          padding: EdgeInsets.only(bottom: i < lines - 1 ? spacing : 0),
          child: FractionallySizedBox(
            widthFactor: width,
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        );
      }),
    ),
  );

  static Widget circle({double radius = 40}) => _shimmer(
    Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
      ),
    ),
  );

  static Widget dashboard() => Column(
    children: [
      _sectionHeader(),
      const SizedBox(height: AppSpacing.sp3),
      card(height: 120),
      const SizedBox(height: AppSpacing.sp4),
      _statsRow(),
      const SizedBox(height: AppSpacing.sp5),
      circle(radius: 50),
      const SizedBox(height: AppSpacing.sp5),
      _sectionHeader(),
      const SizedBox(height: AppSpacing.sp3),
      card(height: 70),
      const SizedBox(height: AppSpacing.sp3),
      card(height: 70),
      const SizedBox(height: AppSpacing.sp3),
      card(height: 70),
    ],
  );

  static Widget _sectionHeader() => _shimmer(
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 22,
        width: 120,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    ),
  );

  static Widget _statsRow() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: List.generate(
        4,
        (_) => Expanded(
          child: _shimmer(
            Container(
              height: 72,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  static Widget _shimmer(Widget child) => Shimmer.fromColors(
    baseColor: AppColors.white.withValues(alpha: 0.08),
    highlightColor: AppColors.white.withValues(alpha: 0.16),
    child: child,
  );
}
