import 'dart:async';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../domain/errors/custom_error.dart';
import '../../../domain/errors/error_logger.dart';
import '../interfaces/local_db_client.dart';
import 'database_error_translator.dart';

/// [LocalDbClient] over a sqflite executor: the database itself or an open
/// transaction, so the same operations work inside and outside of one.
/// Clave de la `Zone` donde [SqfliteDbClient.runInSharedTransaction] guarda su
/// transacción.
final Object _sharedTransactionKey = Object();

class SqfliteDbClient implements LocalDbClient {
  final DatabaseExecutor _executor;
  final ErrorLogger _errorLogger;

  SqfliteDbClient({required this._executor, required this._errorLogger});

  /// La transacción compartida abierta, si este cliente es el de la base y la
  /// operación corre dentro de [runInSharedTransaction].
  Transaction? get _sharedTransaction {
    return _executor is Database
        ? Zone.current[_sharedTransactionKey] as Transaction?
        : null;
  }

  DatabaseExecutor get _currentExecutor => _sharedTransaction ?? _executor;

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
    return _guard(
      () => _currentExecutor.query(
        table,
        distinct: distinct,
        columns: columns,
        where: conditions?.where,
        whereArgs: conditions?.whereArgs,
        groupBy: groupBy,
        having: having,
        orderBy: orderBy,
        limit: limit,
        offset: offset,
      ),
    );
  }

  @override
  Future<List<DbValues>> rawQuery(String sql, [List<Object?>? arguments]) {
    return _guard(() => _currentExecutor.rawQuery(sql, arguments));
  }

  @override
  Future<int> insert(String table, DbValues values) {
    return _guard(
      () => _currentExecutor.insert(
        table,
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      ),
    );
  }

  @override
  Future<int> update(
    String table,
    DbValues values, {
    DbConditionParams? conditions,
  }) {
    return _guard(
      () => _currentExecutor.update(
        table,
        values,
        where: conditions?.where,
        whereArgs: conditions?.whereArgs,
      ),
    );
  }

  @override
  Future<int> delete(String table, {DbConditionParams? conditions}) {
    return _guard(
      () => _currentExecutor.delete(
        table,
        where: conditions?.where,
        whereArgs: conditions?.whereArgs,
      ),
    );
  }

  @override
  Future<int> rawInsert(String sql, [List<Object?>? arguments]) {
    return _guard(() => _currentExecutor.rawInsert(sql, arguments));
  }

  @override
  Future<int> rawUpdate(String sql, [List<Object?>? arguments]) {
    return _guard(() => _currentExecutor.rawUpdate(sql, arguments));
  }

  @override
  Future<int> rawDelete(String sql, [List<Object?>? arguments]) {
    return _guard(() => _currentExecutor.rawDelete(sql, arguments));
  }

  /// Una transacción abierta dentro de otra, o dentro de
  /// [runInSharedTransaction], se une a la de afuera.
  @override
  Future<T> transaction<T>(Future<T> Function(LocalDbClient txn) action) {
    final DatabaseExecutor executor = _currentExecutor;

    return switch (executor) {
      Database() => _guard(
        () => executor.transaction(
          (txn) =>
              action(SqfliteDbClient(executor: txn, errorLogger: _errorLogger)),
        ),
      ),
      _ => action(
        SqfliteDbClient(executor: executor, errorLogger: _errorLogger),
      ),
    };
  }

  /// Corre [action] en una transacción que también toman las operaciones del
  /// cliente de la base hechas dentro de [action], aunque vengan de otra
  /// feature o de otro módulo. Si [action] lanza, se deshace todo. Una llamada
  /// dentro de otra se une a la de afuera.
  @override
  Future<T> runInSharedTransaction<T>(Future<T> Function() action) {
    final DatabaseExecutor executor = _currentExecutor;

    return switch (executor) {
      Database() => _guard(
        () => executor.transaction(
          (txn) => runZoned(action, zoneValues: {_sharedTransactionKey: txn}),
        ),
      ),
      _ => runZoned(action, zoneValues: {_sharedTransactionKey: executor}),
    };
  }

  /// Ejecuta [operation] traduciendo los errores del driver a [CustomError].
  /// Un [CustomError] lanzado dentro de una transacción pasa sin cambios.
  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on DatabaseException catch (error, stackTrace) {
      final CustomError customError = translateDatabaseError(error);

      _errorLogger.record(
        error,
        stackTrace,
        source: ErrorSource.database,
        shownMessage: customError.message,
      );

      throw customError;
    }
  }
}
