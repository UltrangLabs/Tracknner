import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../domain/errors/error_logger.dart';

/// Red de seguridad global. Se instala en `main` antes de `runApp`:
///
/// - Errores del framework (build, layout, paint) → [logger].
/// - Errores asíncronos que nadie capturó → [logger], sin cerrar la app.
/// - El widget que falla se reemplaza por [fallbackBuilder], en lugar de la
///   pantalla roja (debug) o gris (release).
///
/// Nunca muestra el error al usuario: el detalle va solo al log.
void installGlobalErrorHandler({
  required ErrorLogger logger,
  required WidgetBuilder fallbackBuilder,
}) {
  FlutterError.onError = (details) {
    logger.record(
      details.exception,
      details.stack,
      source: ErrorSource.framework,
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.record(error, stackTrace, source: ErrorSource.async);

    return true;
  };

  ErrorWidget.builder = (details) => Builder(builder: fallbackBuilder);
}
