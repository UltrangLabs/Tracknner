import 'package:flutter/foundation.dart';

import '../../domain/errors/error_logger.dart';
import 'logger_adapter.dart' as log_adapter;

/// En debug imprime el error completo en la consola. En release no registra
/// nada por ahora: aquí se conectará un servicio de reportes (Crashlytics,
/// Sentry…) sin cambiar a quienes usan [ErrorLogger].
class ErrorLoggerAdapter implements ErrorLogger {
  @override
  void record(
    Object error,
    StackTrace? stackTrace, {
    required ErrorSource source,
    String? shownMessage,
  }) {
    if (kReleaseMode) {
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
