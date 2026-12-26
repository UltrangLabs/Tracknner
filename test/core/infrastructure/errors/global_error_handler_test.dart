import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/error_logger.dart';
import 'package:running/core/infrastructure/errors/global_error_handler.dart';
import 'package:running/shared/constants/shared_keys.dart';
import 'package:running/shared/widgets/app_error_fallback.dart';

import '../../../helpers/fake_error_logger.dart';

class _FailingWidget extends StatelessWidget {
  const _FailingWidget();

  @override
  Widget build(BuildContext context) {
    throw StateError('fails while building');
  }
}

/// Ganchos de errores en uso al instalar el manejador.
typedef _ErrorHooks = ({
  FlutterExceptionHandler? onError,
  ErrorCallback? platformOnError,
  ErrorWidgetBuilder errorWidgetBuilder,
});

void main() {
  late FakeErrorLogger errorLogger;

  _ErrorHooks currentHooks() {
    return (
      onError: FlutterError.onError,
      platformOnError: PlatformDispatcher.instance.onError,
      errorWidgetBuilder: ErrorWidget.builder,
    );
  }

  /// `flutter_test` usa `FlutterError.onError` para saber cuándo termina un
  /// test: se devuelve en cuanto el test deja de necesitar el manejador, o el
  /// test se cuelga.
  void restoreErrorHandlers(_ErrorHooks hooks) {
    FlutterError.onError = hooks.onError;
    PlatformDispatcher.instance.onError = hooks.platformOnError;
  }

  /// Instala el manejador y devuelve los ganchos anteriores. Todos se
  /// restauran al terminar el test.
  _ErrorHooks install() {
    final _ErrorHooks hooks = currentHooks();

    addTearDown(() {
      restoreErrorHandlers(hooks);
      ErrorWidget.builder = hooks.errorWidgetBuilder;
    });

    installGlobalErrorHandler(
      logger: errorLogger,
      fallbackBuilder: (_) => const AppErrorFallback(),
    );

    return hooks;
  }

  setUp(() => errorLogger = FakeErrorLogger());

  group('installGlobalErrorHandler', () {
    test('records a framework error', () {
      final hooks = install();
      final error = StateError('fails while painting');

      FlutterError.onError!(FlutterErrorDetails(exception: error));
      restoreErrorHandlers(hooks);

      expect(errorLogger.records.single.source, ErrorSource.framework);
      expect(errorLogger.records.single.error, same(error));
    });

    test('records an uncaught async error and handles it', () {
      final hooks = install();
      final error = StateError('nobody caught this');

      final isHandled = PlatformDispatcher.instance.onError!(
        error,
        StackTrace.empty,
      );
      restoreErrorHandlers(hooks);

      expect(isHandled, isTrue);
      expect(errorLogger.records.single.source, ErrorSource.async);
      expect(errorLogger.records.single.error, same(error));
    });

    testWidgets('replaces a widget that fails with the fallback', (
      tester,
    ) async {
      final hooks = install();
      restoreErrorHandlers(hooks);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: _FailingWidget())),
      );

      expect(tester.takeException(), isA<StateError>());
      expect(find.byKey(SharedKeys.errorFallback), findsOneWidget);

      // flutter_test exige restaurarlo antes de que termine el test.
      ErrorWidget.builder = hooks.errorWidgetBuilder;
    });
  });
}
