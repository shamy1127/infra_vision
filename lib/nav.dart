import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/core/enums.dart'; // IMPORTANT: Added for role check
import 'package:infravision/screens/splash_screen.dart';
import 'package:infravision/screens/onboarding_screen.dart';
import 'package:infravision/screens/auth/login_screen.dart';
import 'package:infravision/screens/auth/signup_screen.dart';
import 'package:infravision/screens/auth/admin_signup_screen.dart'; // NEW
import 'package:infravision/screens/admin/admin_dashboard_screen.dart'; // NEW
import 'package:infravision/screens/main_screen.dart';
import 'package:infravision/screens/projects/project_detail_screen.dart';
import 'package:infravision/screens/tasks/task_detail_screen.dart';
import 'package:infravision/screens/notifications/notifications_screen.dart';
import 'package:infravision/screens/profile/profile_screen.dart';
import 'package:infravision/screens/profile/settings_screen.dart';

/// Routes are now managed via a Provider so they can react to Auth changes
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final currentUser =
      ref.watch(currentUserProvider); // Watch user data for role

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authState.when(
        data: (_) => null, error: (_, __) => null, loading: () => null),
    redirect: (context, state) {
      // Check if user is authenticated
      final bool isLoggedIn = authState.value != null;

      final bool isLoggingIn = state.matchedLocation == AppRoutes.login;
      final bool isSigningUp = state.matchedLocation == AppRoutes.signup;
      final bool isAdminSigningUp =
          state.matchedLocation == AppRoutes.adminSignup;
      final bool isOnboarding = state.matchedLocation == AppRoutes.onboarding;
      final bool isSplash = state.matchedLocation == AppRoutes.splash;

      // Logic: If not logged in, allow access to auth-related screens
      if (!isLoggedIn) {
        if (isLoggingIn ||
            isSigningUp ||
            isAdminSigningUp ||
            isOnboarding ||
            isSplash) {
          return null;
        }
        return AppRoutes.login;
      }

      // Logic: If logged in, handle Role-Based Redirection
      if (isLoggedIn) {
        // If they are on Login/Signup/AdminSignup, send them to their dashboard
        if (isLoggingIn || isSigningUp || isAdminSigningUp) {
          if (currentUser?.role == UserRole.ADMIN) {
            return AppRoutes.adminDashboard;
          }
          return AppRoutes.home;
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.signup,
        name: 'signup',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SignupScreen()),
      ),
      // NEW: Admin Signup Route
      GoRoute(
        path: AppRoutes.adminSignup,
        name: 'adminSignup',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AdminSignupScreen()),
      ),
      // NEW: Admin Dashboard Route
      GoRoute(
        path: AppRoutes.adminDashboard,
        name: 'adminDashboard',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AdminDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: MainScreen()),
      ),
      GoRoute(
        path: '${AppRoutes.projectDetail}/:id',
        name: 'projectDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ProjectDetailScreen(projectId: id);
        },
      ),
      GoRoute(
        path: '${AppRoutes.taskDetail}/:id',
        name: 'taskDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TaskDetailScreen(taskId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String adminSignup = '/admin-signup'; // NEW
  static const String adminDashboard = '/admin-dashboard'; // NEW
  static const String home = '/home';
  static const String projectDetail = '/project';
  static const String taskDetail = '/task';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String settings = '/settings';
}
