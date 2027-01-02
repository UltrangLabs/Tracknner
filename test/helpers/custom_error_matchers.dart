import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/errors/custom_error.dart';

Matcher throwsCustomError(int statusCode) {
  return throwsA(
    isA<CustomError>().having(
      (error) => error.statusCode,
      'statusCode',
      statusCode,
    ),
  );
}

Matcher throwsValidationError(String fieldPath) {
  return throwsA(
    isA<CustomError>()
        .having(
          (error) => error.statusCode,
          'statusCode',
          kErrorCodes.badRequest,
        )
        .having(
          (error) => error.errors.map((detail) => detail.path),
          'error paths',
          contains(fieldPath),
        ),
  );
}
