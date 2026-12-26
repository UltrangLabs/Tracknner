import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/error_logger.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/presentation/controllers/base_controller.dart';

import '../../../helpers/fake_error_logger.dart';

class _TestController extends BaseController<void> {
  _TestController({required super.errorLogger});

  bool isDisposedForTest = false;

  @override
  void dispose() {
    isDisposedForTest = true;
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) => executeUseCase(action);
}

void main() {
  late FakeErrorLogger errorLogger;
  late _TestController controller;

  setUp(() {
    errorLogger = FakeErrorLogger();
    controller = _TestController(errorLogger: errorLogger);
  });
  tearDown(() {
    if (!controller.isDisposedForTest) {
      controller.dispose();
    }
  });

  group('BaseController.executeUseCase', () {
    test('shows a safe message and records an unknown error', () async {
      final error = StateError("INSERT INTO User VALUES ('secret')");

      await controller.run(() => throw error);

      expect(controller.errorMessage, kUserErrorMessages.unexpected);
      expect(controller.isLoading, isFalse);

      final record = errorLogger.records.single;
      expect(record.error, same(error));
      expect(record.source, ErrorSource.controller);
      expect(record.shownMessage, kUserErrorMessages.unexpected);
    });

    test('shows the message of a CustomError without recording it', () async {
      await controller.run(
        () => throw CustomError.conflict(
          message: 'Ya hay una carrera en curso',
          path: 'test',
        ),
      );

      expect(controller.errorMessage, 'Ya hay una carrera en curso');
      expect(errorLogger.records, isEmpty);
    });

    test('maps a validation error to its field', () async {
      await controller.run(
        () => throw CustomError.badRequest(
          payload: [(message: 'Nombre requerido', path: 'name')],
          path: 'test',
        ),
      );

      expect(controller.validationErrors, {'name': 'Nombre requerido'});
      expect(controller.errorMessage, isNull);
    });

    test('a load that ends after dispose does not notify', () async {
      final Future<void> pendingLoad = controller.run(
        () => Future<void>.delayed(
          Duration.zero,
          () => throw CustomError.internalServer(path: 'test'),
        ),
      );

      controller.dispose();

      await expectLater(pendingLoad, completes);
    });
  });
}
