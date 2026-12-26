import '../../../../../../core/domain/errors/custom_error.dart';

/// Lee una hora de los datos de entrada y la devuelve en UTC.
/// Acepta un [DateTime] o un texto ISO-8601.
DateTime parseRawTime(Object? rawTime, {required String field}) {
  final DateTime? time = switch (rawTime) {
    final DateTime value => value,
    final String value => DateTime.tryParse(value),
    _ => null,
  };

  if (time == null) {
    throw CustomError.badRequest(
      payload: [(message: 'La hora es inválida', path: field)],
      path: 'Validations',
    );
  }

  return time.toUtc();
}
