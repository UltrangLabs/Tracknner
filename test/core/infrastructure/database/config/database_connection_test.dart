import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/error_logger.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/infrastructure/database/config/database_connection.dart';
import 'package:running/core/infrastructure/database/interfaces/database_migration.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/fake_error_logger.dart';

class _CreateItemTableMigration implements DatabaseMigration {
  @override
  String get id => 'test.items.001';

  @override
  Future<void> up(MigrationExecutor executor) {
    return executor.execute('CREATE TABLE Item (id TEXT PRIMARY KEY)');
  }
}

void main() {
  late DatabaseConnection connection;
  late FakeErrorLogger errorLogger;

  Future<int> countItems() async {
    final rows = await connection.query('Item');

    return rows.length;
  }

  setUp(() async {
    errorLogger = FakeErrorLogger();
    connection = DatabaseConnection(
      migrations: [_CreateItemTableMigration()],
      databaseName: inMemoryDatabasePath,
      errorLogger: errorLogger,
    );
    await connection.initForDesktop();
    await connection.connect();
  });

  tearDown(() => connection.disconnect());

  group('DatabaseConnection errors', () {
    test('hides the driver details behind a safe message', () async {
      await expectLater(
        connection.query('MissingTable'),
        throwsA(
          isA<CustomError>()
              .having(
                (error) => error.statusCode,
                'statusCode',
                kErrorCodes.internalServer,
              )
              .having(
                (error) => error.message,
                'message',
                kUserErrorMessages.storage,
              ),
        ),
      );

      final record = errorLogger.records.single;

      expect(record.error, isA<DatabaseException>());
      expect(record.source, ErrorSource.database);
      expect(record.shownMessage, kUserErrorMessages.storage);
    });

    test('keeps a CustomError thrown inside a transaction', () async {
      await expectLater(
        connection.transaction((txn) async {
          await txn.insert('Item', {'id': 'a'});
          throw CustomError.conflict(path: 'test');
        }),
        throwsA(
          isA<CustomError>().having(
            (error) => error.statusCode,
            'statusCode',
            kErrorCodes.conflict,
          ),
        ),
      );

      expect(await countItems(), 0);
      expect(errorLogger.records, isEmpty);
    });
  });

  group('DatabaseConnection.transaction', () {
    test('commits every operation when the action succeeds', () async {
      await connection.transaction((txn) async {
        await txn.insert('Item', {'id': 'a'});
        await txn.insert('Item', {'id': 'b'});
      });

      expect(await countItems(), 2);
    });

    test('rolls back every operation when the action throws', () async {
      await expectLater(
        connection.transaction((txn) async {
          await txn.insert('Item', {'id': 'a'});
          throw StateError('fails after the first insert');
        }),
        throwsStateError,
      );

      expect(await countItems(), 0);
    });

    test('returns the value of the action', () async {
      final value = await connection.transaction((txn) async {
        await txn.insert('Item', {'id': 'a'});

        return 'done';
      });

      expect(value, 'done');
    });

    test('joins the outer transaction when nested', () async {
      await expectLater(
        connection.transaction((txn) async {
          await txn.transaction((nested) => nested.insert('Item', {'id': 'a'}));
          throw StateError('fails after the nested transaction');
        }),
        throwsStateError,
      );

      expect(await countItems(), 0);
    });
  });
}
