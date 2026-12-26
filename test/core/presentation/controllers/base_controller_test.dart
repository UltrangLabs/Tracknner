import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/presentation/controllers/base_controller.dart';

class _TestController extends BaseController<void> {
  Future<void> run(Future<void> Function() action) => executeUseCase(action);
}

void main() {
  late _TestController controller;

  setUp(() => controller = _TestController());
  tearDown(() => controller.dispose());

  group('BaseController.executeUseCase', () {
    test('shows a safe message instead of an unknown error', () async {
      await controller.run(
        () => throw StateError("INSERT INTO User VALUES ('secret')"),
      );

      expect(controller.errorMessage, kUserErrorMessages.unexpected);
      expect(controller.isLoading, isFalse);
    });

    test('shows the message of a CustomError', () async {
      await controller.run(
        () => throw CustomError.conflict(
          message: 'Ya hay una carrera en curso',
          path: 'test',
        ),
      );

      expect(controller.errorMessage, 'Ya hay una carrera en curso');
    });
  });
}
