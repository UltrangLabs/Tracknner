import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app/di/app_di.dart';
import 'app/router/app_router.dart';
import 'app/run_notification/run_notification_setup.dart';
import 'app/security/security_guard.dart';
import 'core/domain/errors/error_logger.dart';
import 'core/infrastructure/adapters/error_logger_adapter.dart';
import 'core/infrastructure/adapters/logger_adapter.dart' as logger_adapter;
import 'core/infrastructure/config/app_envs.dart';
import 'core/infrastructure/errors/global_error_handler.dart';
import 'core/infrastructure/security/free_rasp_security_monitor.dart';
import 'dev_tools/seeders/dev_seeder.dart';
import 'shared/theme/app_theme.dart';
import 'shared/widgets/app_error_fallback.dart';
import 'shared/widgets/security_blocked_app.dart';
import 'shared/widgets/startup_error_app.dart';

/// Protección de producción; se crea una sola vez, aunque el arranque se reintente.
SecurityGuard? _securityGuard;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ErrorLogger errorLogger = ErrorLoggerAdapter();
  installGlobalErrorHandler(
    logger: errorLogger,
    fallbackBuilder: (_) => const AppErrorFallback(),
  );

  await _startApp(errorLogger);
}

/// Arranca la app. Si falla (p. ej. la base no abre), registra el error y
/// muestra una pantalla que permite reintentar, en lugar de cerrarse.
Future<void> _startApp(ErrorLogger errorLogger) async {
  try {
    AppEnvs.validateRequired();
    await _startSecurityGuard(errorLogger);
    if (_isBlocked) return;

    logger_adapter.logCyanBold('Starting application...');
    await initAppDependencies(AppEnvs.databaseName, errorLogger: errorLogger);
    await runDevSeeder();

    final GoRouter router = createAppRouter(
      initialLocation: await initialLocationFromNotification(),
    );
    await setUpRunNotification(router);

    if (_isBlocked) return;
    runApp(MyApp(router: router));
  } catch (error, stackTrace) {
    errorLogger.record(error, stackTrace, source: ErrorSource.startup);
    await resetAppDependencies();

    if (_isBlocked) return;
    runApp(StartupErrorApp(onRetry: () => _startApp(errorLogger)));
  }
}

class MyApp extends StatelessWidget {
  final GoRouter router;

  const MyApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tracknner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme().theme(),
      routerConfig: router,
    );
  }
}

bool get _isBlocked => _securityGuard?.isBlocked ?? false;

/// Solo en `prod`: vigila root, hooks, depurador, app modificada… y bloquea la
/// app ante las amenazas graves. Si la protección no arranca, también bloquea.
Future<void> _startSecurityGuard(ErrorLogger errorLogger) async {
  if (!AppEnvs.isProdEnvironment || _securityGuard != null) return;

  final guard = SecurityGuard(
    monitor: FreeRaspSecurityMonitor(
      packageName: kReleasePackageName,
      certificateHashes: AppEnvs.securityCertHashList,
      watcherMail: AppEnvs.securityWatcherMail,
    ),
    errorLogger: errorLogger,
    allowSideload: AppEnvs.securityAllowSideload,
    onBlock: () => runApp(const SecurityBlockedApp()),
  );
  _securityGuard = guard;

  try {
    await guard.start();
  } catch (error, stackTrace) {
    errorLogger.record(error, stackTrace, source: ErrorSource.security);
    guard.block();
  }
}
