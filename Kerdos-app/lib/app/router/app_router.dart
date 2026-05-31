import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/features/auth/presentation/screens/login_screen.dart';
import 'package:kerdos/features/auth/presentation/screens/splash_screen.dart';
import 'package:kerdos/features/home/presentation/screens/home_screen.dart';
import 'package:kerdos/features/lessons/presentation/screens/achievements_screen.dart';
import 'package:kerdos/features/lessons/presentation/screens/lesson_screen.dart';
import 'package:kerdos/features/lessons/presentation/screens/lessons_screen.dart';
import 'package:kerdos/features/lessons/presentation/screens/module_path_screen.dart';
import 'package:kerdos/features/profile/presentation/screens/profile_screen.dart';

final routerProvider = GoRouter(
  initialLocation: '/splash',
  debugLogDiagnostics: kDebugMode,
  redirect: (context, state) {
    if (state.uri.scheme == 'com.kerdos.kerdos') {
      return '/splash';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      pageBuilder:
          (context, state) => _slideTransition(const SplashScreen(), state),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder:
          (context, state) => _fadeTransition(const LoginScreen(), state),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      pageBuilder:
          (context, state) => _slideTransition(const HomeScreen(), state),
    ),
    GoRoute(
      path: '/lecciones',
      name: 'lessons',
      pageBuilder:
          (context, state) => _slideTransition(const LessonsScreen(), state),
    ),
    GoRoute(
      path: '/tema/:id',
      name: 'modulePath',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return _slideTransition(ModulePathScreen(moduloId: id), state);
      },
    ),
    GoRoute(
      path: '/leccion/:id',
      name: 'lesson',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return _slideTransition(LessonScreen(leccionId: id), state);
      },
    ),
    GoRoute(
      path: '/logros',
      name: 'achievements',
      pageBuilder:
          (context, state) =>
              _slideTransition(const AchievementsScreen(), state),
    ),
    GoRoute(
      path: '/perfil',
      name: 'profile',
      pageBuilder:
          (context, state) => _slideTransition(const ProfileScreen(), state),
    ),
  ],
);

CustomTransitionPage _slideTransition(Widget child, GoRouterState state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.12, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
          child: child,
        ),
      );
    },
  );
}

CustomTransitionPage _fadeTransition(Widget child, GoRouterState state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
