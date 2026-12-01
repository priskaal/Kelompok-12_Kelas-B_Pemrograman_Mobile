import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/profile/screens/edit_biodata_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/reports/screens/admin/admin_dashboard.dart';
import '../../features/reports/screens/admin/admin_report_detail_screen.dart';
import '../../features/reports/screens/admin/all_reports_screen.dart';
import '../../features/reports/screens/shared/report_detail_screen.dart';
import '../../features/reports/screens/student/create_report_screen.dart';
import '../../features/reports/screens/student/my_reports_screen.dart';
import '../../features/reports/screens/student/student_dashboard.dart';

/// Centralized GoRouter routes and role-aware redirect guards (Owner: Member 4).
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';

  static const String studentHome = '/student/home';
  static const String studentReports = '/student/reports';
  static const String studentReportNew = '/student/reports/new';
  static const String studentProfile = '/student/profile';
  static const String studentEditBiodata = '/student/profile/edit';
  static const String studentNotifications = '/student/notifications';

  static const String adminHome = '/admin/home';
  static const String adminReports = '/admin/reports';
  static const String adminProfile = '/admin/profile';
  static const String adminEditBiodata = '/admin/profile/edit';
  static const String adminNotifications = '/admin/notifications';

  static String studentReportDetail(String id) => '/student/reports/$id';
  static String adminReportDetail(String id) => '/admin/reports/$id';
}

GoRouter createAppRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authProvider,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final status = authProvider.status;
      final user = authProvider.user;

      final isPublicAuthRoute =
          location == AppRoutes.login || location == AppRoutes.register;

      if (status == AuthStatus.initializing) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      if (status == AuthStatus.signedOut ||
          status == AuthStatus.error ||
          user == null) {
        return isPublicAuthRoute ? null : AppRoutes.login;
      }

      final homeRoute = user.isAdmin
          ? AppRoutes.adminHome
          : AppRoutes.studentHome;

      if (location == AppRoutes.splash || isPublicAuthRoute) {
        return homeRoute;
      }

      if (user.isReporter && location.startsWith('/admin')) {
        return AppRoutes.studentHome;
      }
      if (user.isAdmin && location.startsWith('/student')) {
        return AppRoutes.adminHome;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _tabPage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _tabPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) =>
            _slidePage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.studentHome,
        pageBuilder: (context, state) =>
            _tabPage(state, const StudentDashboard()),
      ),
      GoRoute(
        path: AppRoutes.studentReports,
        pageBuilder: (context, state) =>
            _tabPage(state, const MyReportsScreen()),
      ),
      GoRoute(
        path: AppRoutes.studentReportNew,
        pageBuilder: (context, state) =>
            _slidePage(state, const CreateReportScreen()),
      ),
      GoRoute(
        path: '/student/reports/:id',
        pageBuilder: (context, state) => _slidePage(
          state,
          ReportDetailScreen(reportId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.studentProfile,
        pageBuilder: (context, state) => _tabPage(state, const ProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.studentEditBiodata,
        pageBuilder: (context, state) =>
            _slidePage(state, const EditBiodataScreen()),
      ),
      GoRoute(
        path: AppRoutes.studentNotifications,
        pageBuilder: (context, state) =>
            _slidePage(state, const NotificationsScreen()),
      ),
      GoRoute(
        path: AppRoutes.adminHome,
        pageBuilder: (context, state) =>
            _tabPage(state, const AdminDashboard()),
      ),
      GoRoute(
        path: AppRoutes.adminReports,
        pageBuilder: (context, state) =>
            _tabPage(state, const AllReportsScreen()),
      ),
      GoRoute(
        path: '/admin/reports/:id',
        pageBuilder: (context, state) => _slidePage(
          state,
          AdminReportDetailScreen(reportId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminProfile,
        pageBuilder: (context, state) => _tabPage(state, const ProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.adminEditBiodata,
        pageBuilder: (context, state) =>
            _slidePage(state, const EditBiodataScreen()),
      ),
      GoRoute(
        path: AppRoutes.adminNotifications,
        pageBuilder: (context, state) =>
            _slidePage(state, const NotificationsScreen()),
      ),
    ],
  );
}

CustomTransitionPage<void> _tabPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 210),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(opacity: curved, child: child),
      );
    },
  );
}
