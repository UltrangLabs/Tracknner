/// Dónde se atrapó un error.
enum ErrorSource {
  framework,
  async,
  controller,
  database,
  startup,
  notification,
  runClosing,
}

/// Registra el error real para el desarrollo. El usuario solo ve un mensaje
/// seguro; [record] guarda el error original, su stack, su origen y el
/// mensaje que se mostró, para poder compararlos.
abstract class ErrorLogger {
  void record(
    Object error,
    StackTrace? stackTrace, {
    required ErrorSource source,
    String? shownMessage,
  });
}
