import 'package:running/core/domain/errors/error_logger.dart';

typedef RecordedError = ({
  Object error,
  StackTrace? stackTrace,
  ErrorSource source,
  String? shownMessage,
});

/// [ErrorLogger] que guarda lo registrado para comprobarlo en los tests.
class FakeErrorLogger implements ErrorLogger {
  final List<RecordedError> records = [];

  @override
  void record(
    Object error,
    StackTrace? stackTrace, {
    required ErrorSource source,
    String? shownMessage,
  }) {
    records.add((
      error: error,
      stackTrace: stackTrace,
      source: source,
      shownMessage: shownMessage,
    ));
  }
}
