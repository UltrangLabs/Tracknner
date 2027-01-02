import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

import '../../../domain/errors/error_logger.dart';
import '../../adapters/logger_adapter.dart' as log_adapter;
import '../interfaces/database_migration.dart';
import '../interfaces/local_db_client.dart';
import '../migrations/migration_runner.dart';
import 'sqflite_db_client.dart';

class DatabaseConnection implements LocalDbClient {
  final List<DatabaseMigration> migrations;
  final String databaseName;
  final ErrorLogger _errorLogger;

  Database? _sqliteInstance;

  DatabaseConnection({
    required this.migrations,
    required this.databaseName,
    required this._errorLogger,
  });

  Future<void> initForDesktop() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<void> connect() async {
    log_adapter.logBlueBold('Connecting to the database...');

    try {
      final String path = await _resolveDatabasePath();

      final Database db = await openDatabase(path);
      await MigrationRunner(migrations: migrations).run(db);
      _sqliteInstance = db;

      log_adapter.logCyanBold('Successful connection to the database');
    } catch (error) {
      log_adapter.logRedBold(
        '[FATAL] Error connecting to the database during startup',
      );
      log_adapter.logRedBold(error.toString());

      rethrow;
    }
  }

  @override
  Future<List<DbValues>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    DbConditionParams? conditions,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) {
    return _client.query(
      table,
      distinct: distinct,
      columns: columns,
      conditions: conditions,
      groupBy: groupBy,
      having: having,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<List<DbValues>> rawQuery(String sql, [List<Object?>? arguments]) {
    return _client.rawQuery(sql, arguments);
  }

  @override
  Future<int> insert(String table, DbValues values) {
    return _client.insert(table, values);
  }

  @override
  Future<int> update(
    String table,
    DbValues values, {
    DbConditionParams? conditions,
  }) {
    return _client.update(table, values, conditions: conditions);
  }

  @override
  Future<int> delete(String table, {DbConditionParams? conditions}) {
    return _client.delete(table, conditions: conditions);
  }

  @override
  Future<int> rawInsert(String sql, [List<Object?>? arguments]) {
    return _client.rawInsert(sql, arguments);
  }

  @override
  Future<int> rawUpdate(String sql, [List<Object?>? arguments]) {
    return _client.rawUpdate(sql, arguments);
  }

  @override
  Future<int> rawDelete(String sql, [List<Object?>? arguments]) {
    return _client.rawDelete(sql, arguments);
  }

  @override
  Future<T> transaction<T>(Future<T> Function(LocalDbClient txn) action) {
    return _client.transaction(action);
  }

  @override
  Future<T> runInSharedTransaction<T>(Future<T> Function() action) {
    return _client.runInSharedTransaction(action);
  }

  Future<void> disconnect() async {
    if (_sqliteInstance != null) {
      await _sqliteInstance!.close();
      _sqliteInstance = null;
    }
  }

  Future<void> deleteFromDisk() async {
    await disconnect();

    final String path = await _resolveDatabasePath();
    await deleteDatabase(path);

    log_adapter.logYellowBold('Database deleted: $databaseName');
  }

  Future<String> _resolveDatabasePath() async {
    if (databaseName == inMemoryDatabasePath) {
      return inMemoryDatabasePath;
    }

    final Directory documentsDirectory =
        await getApplicationDocumentsDirectory();

    return join(documentsDirectory.path, databaseName);
  }

  SqfliteDbClient get _client {
    final Database? db = _sqliteInstance;

    if (db == null) {
      throw Exception('Database not initialized. Call connect() first.');
    }

    return SqfliteDbClient(executor: db, errorLogger: _errorLogger);
  }
}
