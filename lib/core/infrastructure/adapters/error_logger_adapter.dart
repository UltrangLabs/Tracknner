import 'package:flutter/foundation.dart';

import '../../domain/errors/error_logger.dart';
import '../../domain/security/security_threat.dart';
import 'logger_adapter.dart' as log_adapter;

/// En debug imprime el error completo en la consola. En release escribe solo
/// [releaseLineFor]: el origen y el tipo del error, sin su mensaje, su traza
/// ni datos del usuario. Aquí se conectará un servicio de reportes
/// (Crashlytics, Sentry…) sin cambiar a quienes usan [ErrorLogger].
class ErrorLoggerAdapter implements ErrorLogger {
  @override
  void record(
    Object error,
    StackTrace? stackTrace, {
    required ErrorSource source,
    String? shownMessage,
  }) {
    if (kReleaseMode) {
      debugPrint(releaseLineFor(error, source));
      return;
    }

    log_adapter.logRedBold(
      _describe(error: error, source: source, shownMessage: shownMessage),
      error,
      stackTrace,
    );
  }

  String _describe({
    required Object error,
    required ErrorSource source,
    required String? shownMessage,
  }) {
    final String shown = shownMessage == null
        ? ''
        : '\nMostrado al usuario: $shownMessage';

    return '[${source.name}] ${error.runtimeType}$shown';
  }
}

/// Línea que se registra en release: `[origen] TipoDeError`. El mensaje del
/// error puede traer SQL o datos del usuario, por eso no se incluye. De una
/// amenaza de seguridad se agrega su nombre, que no tiene datos del usuario.
String releaseLineFor(Object error, ErrorSource source) {
  final String line = '[${source.name}] ${error.runtimeType}';

  return error is SecurityThreatDetected ? '$line ${error.threat.name}' : line;
}
