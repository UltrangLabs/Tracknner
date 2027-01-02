import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/infrastructure/errors/error_normalizer.dart';

void main() {
  group('toCustomError', () {
    test('keeps a CustomError as it is', () {
      final error = CustomError.conflict(path: 'test');

      expect(toCustomError(error), same(error));
    });

    test('turns any other error into a safe internal error', () {
      final customError = toCustomError(StateError('SELECT * FROM User'));

      expect(customError.statusCode, kErrorCodes.internalServer);
      expect(customError.message, kUserErrorMessages.unexpected);
    });
  });
}
