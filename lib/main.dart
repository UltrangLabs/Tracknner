import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/di/app_di.dart';
import 'core/infrastructure/adapters/logger_adapter.dart' as logger_adapter;
import 'core/infrastructure/config/app_envs.dart';
import 'core/presentation/routers/app_router.dart';
import 'dev_tools/seeders/dev_seeder.dart';
import 'shared/theme/app_theme.dart';

void main() async {
  AppEnvs.validateRequired();

  WidgetsFlutterBinding.ensureInitialized();

  logger_adapter.logCyanBold('Starting application...');
  await initAppDependencies(AppEnvs.databaseName);
  await runDevSeeder();

  runApp(MyApp(router: createAppRouter()));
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
