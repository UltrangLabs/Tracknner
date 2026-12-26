import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../domain/errors/custom_error.dart';
import '../../../domain/errors/user_error_messages.dart';

const String _errorPath = 'core.infrastructure.database';

/// Código primario de SQLite para «base de datos o disco lleno».
const int _sqliteFull = 13;

/// Traduce un error del driver a un [CustomError] con un mensaje seguro para
/// el usuario. No registra nada: el error original, que puede contener SQL y
/// datos, lo registra quien lo atrapa con un `ErrorLogger`.
CustomError translateDatabaseError(DatabaseException error) {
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
