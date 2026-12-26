import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../domain/errors/custom_error.dart';
import '../../../domain/errors/user_error_messages.dart';
import '../../adapters/logger_adapter.dart' as log_adapter;

const String _errorPath = 'core.infrastructure.database';

/// Código primario de SQLite para «base de datos o disco lleno».
const int _sqliteFull = 13;

/// Traduce un error del driver a un [CustomError] con un mensaje seguro para
/// el usuario. El error original, que puede contener SQL y datos, solo se
/// registra en el log de depuración.
CustomError translateDatabaseError(DatabaseException error) {
  log_adapter.logRedBold('Database operation failed', error);

  return CustomError.internalServer(
    message: databaseErrorMessage(error.getResultCode()),
    path: _errorPath,
  );
}

/// Mensaje para el usuario según el código de resultado de SQLite. Los
/// códigos extendidos guardan el código primario en sus 8 bits bajos.
String databaseErrorMessage(int? resultCode) {
  final int primaryCode = (resultCode ?? 0) & 0xff;

  return primaryCode == _sqliteFull
      ? kUserErrorMessages.storageFull
      : kUserErrorMessages.storage;
}
