import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/infrastructure/database/config/database_error_translator.dart';

void main() {
  group('databaseErrorMessage', () {
    test('asks to free space when the storage is full', () {
      expect(databaseErrorMessage(13), kUserErrorMessages.storageFull);
    });

    test('reads the primary code of an extended result code', () {
      const extendedFullCode = 13 | (1 << 8);

      expect(
        databaseErrorMessage(extendedFullCode),
        kUserErrorMessages.storageFull,
      );
    });

    test('uses the generic storage message for any other code', () {
      expect(databaseErrorMessage(1), kUserErrorMessages.storage);
      expect(databaseErrorMessage(19), kUserErrorMessages.storage);
      expect(databaseErrorMessage(null), kUserErrorMessages.storage);
    });
  });
}
