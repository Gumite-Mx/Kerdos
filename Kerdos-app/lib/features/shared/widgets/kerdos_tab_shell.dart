import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/features/shared/widgets/bottom_nav.dart';

class KerdosTabShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const KerdosTabShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: KerdosBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
