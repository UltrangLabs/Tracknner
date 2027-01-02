import '../../domain/errors/custom_error.dart';
import '../adapters/logger_adapter.dart' as log_adapter;

const String _errorPath = 'core.infrastructure.config.app_envs';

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
  /// carga al arrancar (`make dev SCENARIO=<id>`). En `prod` no se permite.
  static const String seedScenario = String.fromEnvironment(
    'SEED_SCENARIO',
    defaultValue: '',
  );

  /// Solo en `prod`: hashes Base64 del SHA-256 de los certificados de firma
  /// esperados, separados por comas.
  static const String securityCertHashes = String.fromEnvironment(
    'SECURITY_CERT_HASHES',
    defaultValue: '',
  );

  /// Solo en `prod`: correo para los reportes de seguridad.
  static const String securityWatcherMail = String.fromEnvironment(
    'SECURITY_WATCHER_MAIL',
    defaultValue: '',
  );

  /// Solo el APK local de producción (`make build-prod-apk`): la instalación
  /// fuera de Play se registra en vez de bloquear.
  static const bool securityAllowSideload = bool.fromEnvironment(
    'SECURITY_ALLOW_SIDELOAD',
  );

  static const String devEnvironment = 'dev';
  static const String testEnvironment = 'test';
  static const String prodEnvironment = 'prod';

  static const List<String> supportedEnvironments = [
    devEnvironment,
    testEnvironment,
    prodEnvironment,
  ];

  static bool get isDevEnvironment => currentEnv == devEnvironment;

  static bool get isProdEnvironment => currentEnv == prodEnvironment;

  static bool get isSupportedEnvironment =>
      supportedEnvironments.contains(currentEnv);

  /// Hashes de [securityCertHashes], sin espacios ni vacíos.
  static List<String> get securityCertHashList =>
      certHashListFrom(securityCertHashes);

  static List<String> certHashListFrom(String certHashes) {
    return certHashes
        .split(',')
        .map((hash) => hash.trim())
        .where((hash) => hash.isNotEmpty)
        .toList();
  }

  /// Variables obligatorias que faltan o traen un valor no admitido. En `prod`
  /// también se exige la configuración de la protección.
  static List<String> missingEnvsFor({
    required String environment,
    required String databaseName,
    String certHashes = '',
    String watcherMail = '',
  }) {
    final bool isProd = environment == prodEnvironment;

    return [
      if (!supportedEnvironments.contains(environment)) 'ENVIRONMENT',
      if (databaseName.isEmpty) 'databaseName',
      if (isProd && certHashListFrom(certHashes).isEmpty)
        'SECURITY_CERT_HASHES',
      if (isProd && watcherMail.trim().isEmpty) 'SECURITY_WATCHER_MAIL',
    ];
  }

  /// Variables que el entorno no admite: en `prod` nunca se siembran datos.
  static List<String> forbiddenEnvsFor({
    required String environment,
    required String seedScenario,
  }) {
    return [
      if (environment == prodEnvironment && seedScenario.isNotEmpty)
        'SEED_SCENARIO',
    ];
  }

  static void validateRequired() {
    final missingEnvs = missingEnvsFor(
      environment: currentEnv,
      databaseName: databaseName,
      certHashes: securityCertHashes,
      watcherMail: securityWatcherMail,
    );

    if (missingEnvs.isNotEmpty) {
      log_adapter.logRedBold(
        ' 🚨 FATAL ERROR: VARIABLES DE ENTORNO FALTANTES 🚨\n'
        'Detalle: No se inyectaron las siguientes variables obligatorias: \n'
        '${_envsList(missingEnvs)}',
      );

      log_adapter.logYellowBold(
        '\nAcción: Revisa tus archivos .env.dev / .env.test / .env.prod o tu configuración en launch.json / Makefile.',
      );

      throw CustomError.internalServer(
        message: 'Variables de entorno faltantes: ${missingEnvs.join(', ')}',
        path: _errorPath,
      );
    }

    final forbiddenEnvs = forbiddenEnvsFor(
      environment: currentEnv,
      seedScenario: seedScenario,
    );

    if (forbiddenEnvs.isNotEmpty) {
      log_adapter.logRedBold(
        ' 🚨 FATAL ERROR: VARIABLES NO PERMITIDAS EN $currentEnv 🚨\n'
        'Detalle: Estas variables solo se usan en desarrollo: \n'
        '${_envsList(forbiddenEnvs)}',
      );

      throw CustomError.internalServer(
        message:
            'Variables no permitidas en $currentEnv: ${forbiddenEnvs.join(', ')}',
        path: _errorPath,
      );
    }
  }

  static String _envsList(List<String> envs) {
    return envs.map((env) => '  - $env \n').join();
  }
}
