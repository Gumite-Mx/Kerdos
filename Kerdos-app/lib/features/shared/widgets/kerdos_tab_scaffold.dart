import 'package:flutter/material.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/features/shared/widgets/kerdos_header.dart';

class KerdosTabScaffold extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBanner;
  final Widget? bannerContent;
  final EdgeInsetsGeometry bodyPadding;
  final List<Widget>? footer;

  const KerdosTabScaffold({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.showBanner = false,
    this.bannerContent,
    this.bodyPadding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Container(
        color: AppColors.forest,
        child: SafeArea(
          child: Container(
            color: AppColors.white,
            child: ListView(
              padding: bodyPadding,
              children: [
                if (title != null) ...[
                  const SizedBox(height: 4),
                  KerdosHeader(
                    title: title!,
                    subtitle: subtitle,
                    actions: actions,
                    leading: leading,
                  ),
                  const SizedBox(height: 16),
                ],
                if (showBanner && bannerContent != null) ...[
                  bannerContent!,
                  const SizedBox(height: 24),
                ],
                child,
                if (footer != null) ...footer!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
