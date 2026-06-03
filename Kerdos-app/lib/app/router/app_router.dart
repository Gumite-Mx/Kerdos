import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kerdos/features/auth/domain/repositories/auth_repository.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_router_bridge.dart';
import 'package:kerdos/features/auth/presentation/screens/login_screen.dart';
import 'package:kerdos/features/auth/presentation/screens/splash_screen.dart';
import 'package:kerdos/features/home/presentation/screens/home_screen.dart';
import 'package:kerdos/features/lessons/presentation/screens/achievements_screen.dart';
import 'package:kerdos/features/lessons/presentation/screens/lesson_screen.dart';
import 'package:kerdos/features/lessons/presentation/screens/module_path_screen.dart';
import 'package:kerdos/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:kerdos/features/profile/presentation/screens/profile_screen.dart';
import 'package:kerdos/features/shared/widgets/kerdos_tab_shell.dart';

final routerProvider = GoRouter(
  initialLocation: '/splash',
  refreshListenable: authChangeNotifier,
  redirect: (context, state) {
    if (state.uri.scheme == 'com.kerdos.kerdos') {
      return '/splash';
    }

    final authState = currentAuthState;
    final isUnauthenticated =
        authState is AuthUnauthenticated || authState is AuthInitial;
    final isOnAuthPage = state.matchedLocation == '/login' ||
        state.matchedLocation == '/splash';

    if (isUnauthenticated && !isOnAuthPage) {
      return '/login';
    }

    if (authState is AuthAuthenticated && isOnAuthPage) {
      return '/home';
    }

    return null;
  },
  debugLogDiagnostics: kDebugMode,
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      pageBuilder:
          (context, state) => _fadeTransition(const SplashScreen(), state),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder:
          (context, state) => _fadeTransition(const LoginScreen(), state),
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
      path: '/editar-perfil',
      name: 'editProfile',
      pageBuilder:
          (context, state) =>
              _slideTransition(const EditProfileScreen(), state),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return KerdosTabShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              pageBuilder: (context, state) =>
                  _tabTransition(const HomeScreen(), state),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/logros',
              name: 'achievements',
              pageBuilder: (context, state) =>
                  _tabTransition(const AchievementsScreen(), state),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/perfil',
              name: 'profile',
              pageBuilder: (context, state) =>
                  _tabTransition(const ProfileScreen(), state),
            ),
          ],
        ),
      ],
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

CustomTransitionPage _tabTransition(Widget child, GoRouterState state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      );
    },
  );
}
