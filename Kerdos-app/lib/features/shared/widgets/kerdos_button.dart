import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';

enum KerdosButtonVariant { primary, secondary, outlined, google, wine }

class KerdosButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final IconData? icon;
  final KerdosButtonVariant variant;
  final double? width;
  final double height;

  const KerdosButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.variant = KerdosButtonVariant.primary,
    this.width,
    this.height = 56,
  });

  const KerdosButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.width,
    this.height = 56,
  }) : variant = KerdosButtonVariant.primary;

  const KerdosButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.width,
    this.height = 56,
  }) : variant = KerdosButtonVariant.secondary;

  const KerdosButton.outlined({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.width,
    this.height = 56,
  }) : variant = KerdosButtonVariant.outlined;

  const KerdosButton.google({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = 56,
  }) : icon = null,
       variant = KerdosButtonVariant.google,
       isDisabled = false;

  const KerdosButton.wine({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.width,
    this.height = 56,
  }) : variant = KerdosButtonVariant.wine;

  @override
  State<KerdosButton> createState() => _KerdosButtonState();
}

class _KerdosButtonState extends State<KerdosButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 0.96,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _enabled =>
      widget.onPressed != null && !widget.isLoading && !widget.isDisabled;

  void _onTapDown(TapDownDetails _) {
    if (!_enabled) return;
    _controller.forward();
  }

  void _onTapUp(TapUpDetails _) {
    if (!_enabled) return;
    _controller.reverse();
    HapticFeedback.lightImpact();
    widget.onPressed?.call();
  }

  void _onTapCancel() {
    if (!_enabled) return;
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = !_enabled;

    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (context, _) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            child: _buildContent(isDisabled),
          ),
        );
      },
    );
  }

  Widget _buildContent(bool isDisabled) {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height,
      decoration: _buildDecoration(isDisabled),
      child: Center(
        child: widget.isLoading ? _buildLoader() : _buildLabel(isDisabled),
      ),
    );
  }

  BoxDecoration _buildDecoration(bool isDisabled) {
    switch (widget.variant) {
      case KerdosButtonVariant.primary:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors:
                isDisabled
                    ? [AppColors.neutral200, AppColors.neutral200]
                    : [AppColors.primaryLight, AppColors.primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            if (!isDisabled)
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        );
      case KerdosButtonVariant.secondary:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDisabled ? AppColors.neutral200 : AppColors.secondary,
          boxShadow: [
            if (!isDisabled)
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        );
      case KerdosButtonVariant.outlined:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.transparent,
          border: Border.all(
            color: isDisabled ? AppColors.neutral200 : AppColors.primary,
            width: 2,
          ),
        );
      case KerdosButtonVariant.google:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.white,
          border: Border.all(color: AppColors.neutral200, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.neutral900.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        );
      case KerdosButtonVariant.wine:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors:
                isDisabled
                    ? [AppColors.neutral200, AppColors.neutral200]
                    : [AppColors.wine, AppColors.wineDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            if (!isDisabled)
              BoxShadow(
                color: AppColors.wine.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        );
    }
  }

  Widget _buildLoader() {
    return SizedBox(
      width: 24,
      height: 24,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(
          widget.variant == KerdosButtonVariant.outlined
              ? AppColors.primary
              : AppColors.white,
        ),
      ),
    );
  }

  Widget _buildLabel(bool isDisabled) {
    final color = _labelColor(isDisabled);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.variant == KerdosButtonVariant.google) ...[
          Image.network(
            'https://www.google.com/favicon.ico',
            width: 20,
            height: 20,
            errorBuilder:
                (_, __, ___) => const Icon(
                  Icons.g_mobiledata,
                  size: 28,
                  color: AppColors.neutral600,
                ),
          ),
          const SizedBox(width: 12),
        ],
        if (widget.icon != null &&
            widget.variant != KerdosButtonVariant.google) ...[
          Icon(widget.icon, size: 20, color: color),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: AppTypography.textTheme.labelLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _labelColor(bool isDisabled) {
    if (isDisabled) return AppColors.neutral400;
    switch (widget.variant) {
      case KerdosButtonVariant.primary:
      case KerdosButtonVariant.secondary:
      case KerdosButtonVariant.wine:
        return AppColors.white;
      case KerdosButtonVariant.outlined:
        return AppColors.primary;
      case KerdosButtonVariant.google:
        return AppColors.neutral900;
    }
  }
}
