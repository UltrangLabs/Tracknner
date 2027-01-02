import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/infrastructure/database/interfaces/database_migration.dart';
import 'package:running/core/infrastructure/database/migrations/migration_runner.dart';
import 'package:running/core/infrastructure/database/migrations/profile/create_user_table_migration.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/custom_error_matchers.dart';

class _CreateTableMigration implements DatabaseMigration {
  @override
  final String id;
  final String _table;
  int timesApplied = 0;

  _CreateTableMigration({required this.id, required this._table});

  @override
  Future<void> up(MigrationExecutor executor) async {
    timesApplied++;
    await executor.execute('CREATE TABLE $_table (id TEXT PRIMARY KEY)');
  }
}

class _FailingMigration implements DatabaseMigration {
  @override
  String get id => 'test.failing.001';

  @override
  Future<void> up(MigrationExecutor executor) async {
    await executor.execute('CREATE TABLE HalfDone (id TEXT PRIMARY KEY)');
    await executor.execute('THIS IS NOT SQL');
  }
}

final DateTime _fixedNow = DateTime.utc(2026, 12, 20, 10);

DateTime _fixedClock() => _fixedNow;

Future<Set<String>> _readTables(Database db) async {
  final rows = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  );

  return rows.map((row) => row['name'] as String).toSet();
}

Future<List<String>> _readAppliedIds(Database db) async {
  final rows = await db.query(kSchemaMigrationsTable, orderBy: 'rowid');

  return rows.map((row) => row['id'] as String).toList();
}

void main() {
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
  });

  tearDown(() => db.close());

  group('MigrationRunner', () {
    test('applies every migration in order on a new database', () async {
      final runner = MigrationRunner(
        migrations: [
          _CreateTableMigration(id: 'test.first.001', table: 'First'),
          _CreateTableMigration(id: 'test.second.001', table: 'Second'),
        ],
        getCurrentTime: _fixedClock,
      );

      await runner.run(db);

      expect(await _readTables(db), containsAll(['First', 'Second']));
      expect(await _readAppliedIds(db), ['test.first.001', 'test.second.001']);

      final rows = await db.query(kSchemaMigrationsTable);
      expect(rows.first['appliedAt'], _fixedNow.toIso8601String());
    });

    test('does not repeat a migration that was already applied', () async {
      final first = _CreateTableMigration(id: 'test.first.001', table: 'First');
      await MigrationRunner(migrations: [first]).run(db);

      final second = _CreateTableMigration(
        id: 'test.second.001',
        table: 'Second',
      );
      await MigrationRunner(migrations: [first, second]).run(db);

      expect(first.timesApplied, 1);
      expect(second.timesApplied, 1);
      expect(await _readAppliedIds(db), ['test.first.001', 'test.second.001']);
    });

    test(
      'adopts a database created before migrations without losing data',
      () async {
        await db.execute('''
          CREATE TABLE User (
            userId TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            virtualCoins INTEGER NOT NULL DEFAULT 0,
            currentStreak INTEGER NOT NULL DEFAULT 0,
            highestStreak INTEGER NOT NULL DEFAULT 0,
            isPremium BOOLEAN NOT NULL CHECK (isPremium IN (0, 1)) DEFAULT 0
          )
        ''');
        await db.insert('User', {'userId': 'user-1', 'name': 'Ana'});

        await MigrationRunner(migrations: [CreateUserTableMigration()]).run(db);

        final users = await db.query('User');
        expect(users, hasLength(1));
        expect(users.first['name'], 'Ana');
        expect(await _readAppliedIds(db), ['profile.account.001']);
      },
    );

    test('rolls back a failing migration and stops there', () async {
      final next = _CreateTableMigration(id: 'test.next.001', table: 'Next');
      final runner = MigrationRunner(migrations: [_FailingMigration(), next]);

      await expectLater(runner.run(db), throwsA(isA<DatabaseException>()));

      expect(await _readTables(db), isNot(contains('HalfDone')));
      expect(next.timesApplied, 0);
      expect(await _readAppliedIds(db), isEmpty);
    });

    test('rejects two migrations with the same id', () async {
      final runner = MigrationRunner(
        migrations: [
          _CreateTableMigration(id: 'test.same.001', table: 'First'),
          _CreateTableMigration(id: 'test.same.001', table: 'Second'),
        ],
      );

      await expectLater(
        runner.run(db),
        throwsCustomError(kErrorCodes.internalServer),
      );
      expect(await _readTables(db), isNot(contains('First')));
    });
  });
}
