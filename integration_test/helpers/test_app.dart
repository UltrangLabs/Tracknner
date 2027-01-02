import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:running/app/di/app_di.dart';
import 'package:running/app/router/app_router.dart';
import 'package:running/app/run_notification/run_notification_setup.dart';
import 'package:running/core/infrastructure/adapters/error_logger_adapter.dart';
import 'package:running/core/infrastructure/config/app_envs.dart';
import 'package:running/core/infrastructure/database/config/database_connection.dart';
import 'package:running/main.dart' show MyApp;

typedef SeedDatabase = Future<void> Function();

const String _testEnvironment = 'test';

void useIntegrationTestApp() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  tearDown(resetAppDependencies);
}

Future<void> pumpTestApp(WidgetTester tester, {SeedDatabase? seed}) async {
  _validateTestEnvironment();

  await resetAppDependencies();
  await _deleteTestDatabase();
  await initAppDependencies(AppEnvs.databaseName);
  await seed?.call();

  final GoRouter router = createAppRouter();
  await setUpRunNotification(router);

  await tester.pumpWidget(MyApp(router: router));
}

void _validateTestEnvironment() {
  AppEnvs.validateRequired();

  if (AppEnvs.currentEnv != _testEnvironment) {
    throw TestFailure(
      'Los tests de integración borran la base "${AppEnvs.databaseName}": '
      'ejecútalos con --dart-define-from-file=.env.test '
      '(ENVIRONMENT=$_testEnvironment).',
    );
  }
}

Future<void> _deleteTestDatabase() async {
  final connection = DatabaseConnection(
    migrations: const [],
    databaseName: AppEnvs.databaseName,
    errorLogger: ErrorLoggerAdapter(),
  );

  await connection.initForDesktop();
  await connection.deleteFromDisk();
}
