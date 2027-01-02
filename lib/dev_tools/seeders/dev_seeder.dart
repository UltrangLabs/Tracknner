import '../../app/di/app_di.dart';
import '../../core/di/injection_container.dart';
import '../../core/domain/errors/custom_error.dart';
import '../../core/domain/errors/error_logger.dart';
import '../../core/infrastructure/adapters/logger_adapter.dart' as log_adapter;
import '../../core/infrastructure/config/app_envs.dart';
import '../../core/infrastructure/database/config/database_connection.dart';
import 'dev_scenario.dart';
import 'dev_scenarios_registry.dart';

const String _errorPath = 'dev_tools.seeders.dev_seeder';

/// Carga el escenario de `SEED_SCENARIO` sobre una base de dev vacía.
///
/// Se llama después de `initAppDependencies`. No hace nada fuera de
/// `ENVIRONMENT=dev` ni si `SEED_SCENARIO` está vacío.
Future<void> runDevSeeder() async {
  if (!AppEnvs.isDevEnvironment || AppEnvs.seedScenario.isEmpty) return;

  _validateUniqueIds();
  final scenario = _findScenario(AppEnvs.seedScenario);

  log_adapter.logYellowBold(
    'Cargando escenario de desarrollo: ${scenario.id} '
    '(#${scenario.ticket})\n${scenario.description}',
  );

  final ErrorLogger errorLogger = sl<ErrorLogger>();

  await resetAppDependencies();
  await _deleteDevDatabase(errorLogger);
  await initAppDependencies(AppEnvs.databaseName, errorLogger: errorLogger);
  await scenario.seed();

  log_adapter.logCyanBold('Escenario cargado: ${scenario.id}');
}

void _validateUniqueIds() {
  final ids = <String>{};
  final duplicatedIds = kDevScenarios
      .map((scenario) => scenario.id)
      .where((id) => !ids.add(id))
      .toSet();

  if (duplicatedIds.isNotEmpty) {
    throw CustomError.internalServer(
      message:
          'Escenarios de desarrollo repetidos: ${duplicatedIds.join(', ')}',
      path: _errorPath,
    );
  }
}

DevScenario _findScenario(String id) {
  for (final scenario in kDevScenarios) {
    if (scenario.id == id) return scenario;
  }

  log_adapter.logRedBold(
    'Escenario de desarrollo desconocido: $id\n'
    'Escenarios disponibles:\n${_availableScenarios()}',
  );

  throw CustomError.notFound(
    message: 'Escenario de desarrollo desconocido: $id',
    path: _errorPath,
  );
}

String _availableScenarios() {
  return kDevScenarios
      .map((scenario) => '  - ${scenario.id}: ${scenario.description}')
      .join('\n');
}

Future<void> _deleteDevDatabase(ErrorLogger errorLogger) async {
  final connection = DatabaseConnection(
    migrations: const [],
    databaseName: AppEnvs.databaseName,
    errorLogger: errorLogger,
  );

  await connection.initForDesktop();
  await connection.deleteFromDisk();
}
