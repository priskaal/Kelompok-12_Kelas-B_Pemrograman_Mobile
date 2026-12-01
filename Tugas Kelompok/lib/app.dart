import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/mock_auth_repository.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/notifications/data/mock_notification_repository.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/notifications/providers/notification_provider.dart';
import 'features/notifications/services/local_notification_service.dart';
import 'features/reports/data/mock_report_repository.dart';
import 'features/reports/data/report_repository.dart';
import 'features/reports/providers/report_provider.dart';

/// Root FixCampus application widget composing Provider and GoRouter (Owner: Member 4).
class FixCampusApp extends StatefulWidget {
  const FixCampusApp({
    super.key,
    this.authRepository,
    this.reportRepository,
    this.notificationRepository,
    this.localNotificationService,
    this.isMockMode = true,
  });

  final AuthRepository? authRepository;
  final ReportRepository? reportRepository;
  final NotificationRepository? notificationRepository;
  final LocalNotificationService? localNotificationService;
  final bool isMockMode;

  @override
  State<FixCampusApp> createState() => _FixCampusAppState();
}

class _FixCampusAppState extends State<FixCampusApp> {
  late final AuthRepository _authRepository;
  late final AuthProvider _authProvider;
  late final ReportRepository _reportRepository;
  late final NotificationRepository _notificationRepository;
  late final LocalNotificationService _localNotificationService;
  late final ThemeProvider _themeProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authRepository = widget.authRepository ?? MockAuthRepository();
    _authProvider = AuthProvider(repository: _authRepository);
    _reportRepository =
        widget.reportRepository ??
        MockReportRepository(
          currentUserIdProvider: () => _authProvider.user?.uid,
        );
    _notificationRepository =
        widget.notificationRepository ?? MockNotificationRepository();
    _localNotificationService =
        widget.localNotificationService ??
        LocalNotificationService(enabled: !widget.isMockMode);
    if (!widget.isMockMode) {
      _localNotificationService.initialize();
    }
    _themeProvider = ThemeProvider()..load();
    _router = createAppRouter(_authProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    _themeProvider.dispose();
    _authProvider.dispose();
    if (widget.authRepository == null &&
        _authRepository is MockAuthRepository) {
      _authRepository.dispose();
    }
    if (widget.reportRepository == null &&
        _reportRepository is MockReportRepository) {
      _reportRepository.dispose();
    }
    if (widget.notificationRepository == null &&
        _notificationRepository is MockNotificationRepository) {
      _notificationRepository.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<bool>.value(value: widget.isMockMode),
        ChangeNotifierProvider<ThemeProvider>.value(value: _themeProvider),
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProxyProvider<AuthProvider, ReportProvider>(
          create: (_) => ReportProvider(repository: _reportRepository),
          update: (_, auth, reports) {
            final provider =
                reports ?? ReportProvider(repository: _reportRepository);
            provider.syncSession(auth.user);
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, NotificationProvider>(
          create: (_) => NotificationProvider(
            repository: _notificationRepository,
            localService: _localNotificationService,
          ),
          update: (_, auth, notifications) {
            final provider =
                notifications ??
                NotificationProvider(
                  repository: _notificationRepository,
                  localService: _localNotificationService,
                );
            provider.syncSession(auth.user);
            return provider;
          },
        ),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.select<ThemeProvider, ThemeMode>(
            (theme) => theme.themeMode,
          );
          return MaterialApp.router(
            title: 'SiPajamma',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
