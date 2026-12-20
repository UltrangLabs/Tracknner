import '../../domain/errors/custom_error.dart';
import '../adapters/logger_adapter.dart' as log_adapter;

class AppEnvs {
  AppEnvs._();

  static const String currentEnv = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: '',
  );

  static const String databaseName = String.fromEnvironment(
    'databaseName',
    defaultValue: '',
  );

  /// Opcional, solo en `dev`: escenario de `lib/dev_tools/seeders/` que se
  /// carga al arrancar (`make dev SCENARIO=<id>`).
  static const String seedScenario = String.fromEnvironment(
    'SEED_SCENARIO',
    defaultValue: '',
  );

  static const String devEnvironment = 'dev';

  static const List<String> supportedEnvironments = [devEnvironment, 'test'];

  static bool get isDevEnvironment => currentEnv == devEnvironment;

  static bool get isSupportedEnvironment =>
      supportedEnvironments.contains(currentEnv);

  static void validateRequired() {
    final missingEnvs = <String>[];

    if (!isSupportedEnvironment) missingEnvs.add('ENVIRONMENT');
    if (databaseName.isEmpty) missingEnvs.add('databaseName');

    if (missingEnvs.isNotEmpty) {
      String envsList = '';
      for (final env in missingEnvs) {
        envsList += '  - $env \n';
      }

      log_adapter.logRedBold(
        ' 🚨 FATAL ERROR: VARIABLES DE ENTORNO FALTANTES 🚨\n'
        'Detalle: No se inyectaron las siguientes variables obligatorias: \n'
        '$envsList',
      );

      log_adapter.logYellowBold(
        '\nAcción: Revisa tus archivos .env.dev / .env.test o tu configuración en launch.json / Makefile.',
      );

      throw CustomError.internalServer(
        message: 'Variables de entorno faltantes: ${missingEnvs.join(', ')}',
        path: 'core.infrastructure.config.app_envs',
      );
    }
  }
}
