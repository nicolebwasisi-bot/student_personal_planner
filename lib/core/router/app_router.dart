import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/courses/courses_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/change_password_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/study/study_screen.dart';
import '../../features/tasks/task_detail_screen.dart';
import '../../features/tasks/task_form_screen.dart';
import '../../shared/animations/page_transitions.dart';
import 'app_shell.dart';

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(this._ref) {
    _ref.listen(authProvider, (previous, next) {
      if (previous?.isAuthenticated != next.isAuthenticated) {
        notifyListeners();
      }
    });
  }

  final Ref _ref;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthListenable(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authListenable,
    redirect: (context, state) {
      final isAuthenticated = ref.read(authProvider).isAuthenticated;
      final goingTo = state.matchedLocation;
      final isAuthRoute = goingTo == '/login' || goingTo == '/signup';
      final isSplash = goingTo == '/splash';
      final isOnboarding = goingTo == '/onboarding';

      if (isSplash) return null;
      if (!isAuthenticated && !isAuthRoute && !isOnboarding) return '/login';
      if (isAuthenticated && (isAuthRoute || isOnboarding)) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => risePage(key: state.pageKey, child: const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => risePage(key: state.pageKey, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => risePage(key: state.pageKey, child: const LoginScreen()),
      ),
      GoRoute(
        path: '/signup',
        pageBuilder: (context, state) => risePage(key: state.pageKey, child: const SignupScreen()),
      ),
      GoRoute(
        path: '/task/new',
        pageBuilder: (context, state) => risePage(key: state.pageKey, child: const TaskFormScreen()),
      ),
      GoRoute(
        path: '/task/:id/edit',
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: TaskFormScreen(taskId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        path: '/task/:id',
        pageBuilder: (context, state) => driftPage(
          key: state.pageKey,
          child: TaskDetailScreen(taskId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/change-password',
        pageBuilder: (context, state) => driftPage(key: state.pageKey, child: const ChangePasswordScreen()),
      ),
      GoRoute(
        path: '/courses',
        pageBuilder: (context, state) => driftPage(key: state.pageKey, child: const CoursesScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/calendar', builder: (context, state) => const CalendarScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/study', builder: (context, state) => const StudyScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
          ]),
        ],
      ),
    ],
  );
});
