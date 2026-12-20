import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../domain/errors/custom_error.dart';
import '../../adapters/clock_adapter.dart';
import '../../adapters/logger_adapter.dart' as log_adapter;
import '../interfaces/database_migration.dart';

const String kSchemaMigrationsTable = 'schema_migrations';

const String _errorPath = 'MigrationRunner.run';

/// Applies, in order, the migrations that are not yet recorded in
/// [kSchemaMigrationsTable]. Each migration runs in its own transaction
/// together with its record, so a failure leaves no half-applied migration.
class MigrationRunner {
  final List<DatabaseMigration> _migrations;
  final GetCurrentTime _getCurrentTime;

  MigrationRunner({
    required this._migrations,
    this._getCurrentTime = currentUtcTime,
  });

  Future<void> run(Database db) async {
    _ensureUniqueIds();
    await _createHistoryTable(db);

    final Set<String> appliedIds = await _readAppliedIds(db);

    for (final DatabaseMigration migration in _migrations) {
      if (appliedIds.contains(migration.id)) continue;

      log_adapter.logYellowBold('Applying migration: ${migration.id}...');
      await db.transaction((txn) async {
        await migration.up(_SqfliteMigrationExecutor(txn));
        await txn.insert(kSchemaMigrationsTable, {
          'id': migration.id,
          'appliedAt': _getCurrentTime().toIso8601String(),
        });
      });
    }
  }

  void _ensureUniqueIds() {
    final Set<String> ids = {};

    for (final DatabaseMigration migration in _migrations) {
      if (!ids.add(migration.id)) {
        throw CustomError.internalServer(
          message: 'Migración duplicada: ${migration.id}',
          path: _errorPath,
        );
      }
    }
  }

  Future<void> _createHistoryTable(Database db) {
    return db.execute('''
      CREATE TABLE IF NOT EXISTS $kSchemaMigrationsTable (
        id TEXT PRIMARY KEY,
        appliedAt TEXT NOT NULL
      )
    ''');
  }

  Future<Set<String>> _readAppliedIds(Database db) async {
    final rows = await db.query(kSchemaMigrationsTable, columns: ['id']);

    return rows.map((row) => row['id'] as String).toSet();
  }
}

class _SqfliteMigrationExecutor implements MigrationExecutor {
  final DatabaseExecutor _executor;

  const _SqfliteMigrationExecutor(this._executor);

  @override
  Future<void> execute(String sql) => _executor.execute(sql);
}
