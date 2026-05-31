import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:kerdos/app/theme/app_colors.dart';

class KerdosBottomNav extends StatefulWidget {
  final int currentIndex;

  const KerdosBottomNav({super.key, required this.currentIndex});

  @override
  State<KerdosBottomNav> createState() => _KerdosBottomNavState();
}

class _KerdosBottomNavState extends State<KerdosBottomNav>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _bounceAnim = CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void didUpdateWidget(KerdosBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _bounceController.reset();
      _bounceController.forward();
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _onTap(BuildContext context, int index) {
    if (index == widget.currentIndex) return;
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/lecciones');
      case 2:
        context.go('/logros');
      case 3:
        context.go('/perfil');
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(
        icon: LucideIcons.home,
        activeIcon: LucideIcons.home,
        label: 'Inicio',
      ),
      _NavItem(
        icon: LucideIcons.bookOpen,
        activeIcon: LucideIcons.bookOpen,
        label: 'Lecciones',
      ),
      _NavItem(
        icon: LucideIcons.trophy,
        activeIcon: LucideIcons.trophy,
        label: 'Logros',
      ),
      _NavItem(
        icon: LucideIcons.user,
        activeIcon: LucideIcons.user,
        label: 'Perfil',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.forest,
        border: Border(
          top: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final isActive = widget.currentIndex == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => _onTap(context, i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedBuilder(
                    animation: _bounceAnim,
                    builder: (context, _) {
                      final bounce = isActive ? _bounceAnim.value : 1.0;
                      return Transform.scale(
                        scale: isActive ? 1.0 + (bounce - 1.0) * 0.08 : 1.0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 6),
                            Icon(
                              isActive ? items[i].activeIcon : items[i].icon,
                              size: 24,
                              color:
                                  isActive
                                      ? AppColors.primaryLight
                                      : AppColors.white.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              width: isActive ? 20 : 0,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(2),
                                boxShadow:
                                    isActive
                                        ? [
                                          BoxShadow(
                                            color: AppColors.primaryLight
                                                .withValues(alpha: 0.4),
                                            blurRadius: 6,
                                          ),
                                        ]
                                        : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              items[i].label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight:
                                    isActive
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                color:
                                    isActive
                                        ? AppColors.primaryLight
                                        : AppColors.white.withValues(
                                          alpha: 0.5,
                                        ),
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
