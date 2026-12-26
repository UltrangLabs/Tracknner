import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../domain/errors/custom_error.dart';
import '../../domain/errors/user_error_messages.dart';
import '../database/config/database_error_translator.dart';

const String _errorPath = 'core.infrastructure.errors';

/// Lleva cualquier error a nuestro formato: un [CustomError] queda igual, un
/// error de la base se traduce y cualquier otro pasa a ser un error interno
/// con un mensaje genérico. No registra nada: registra quien atrapa el error.
CustomError toCustomError(Object error) {
  return switch (error) {
    CustomError() => error,
    DatabaseException() => translateDatabaseError(error),
    _ => CustomError.internalServer(
      message: kUserErrorMessages.unexpected,
      path: _errorPath,
    ),
  };
}
