import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/error_logger.dart';
import 'package:running/core/infrastructure/adapters/error_logger_adapter.dart';

void main() {
  group('releaseLineFor', () {
    test('keeps only the source and the error type', () {
      final line = releaseLineFor(
        StateError('SELECT * FROM User WHERE name = "Ana"'),
        ErrorSource.database,
      );

      expect(line, '[database] StateError');
    });

    test('names the source of the error', () {
      expect(
        releaseLineFor(const FormatException('bad'), ErrorSource.startup),
        '[startup] FormatException',
      );
    });
  });
}
