import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/app/theme/app_theme.dart';

class KerdosApp extends StatelessWidget {
  final GoRouter router;

  const KerdosApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Kerdos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
