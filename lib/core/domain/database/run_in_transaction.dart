/// Corre [action] de forma atómica: lo que escriban los casos de uso que se
/// llamen dentro (de cualquier feature o módulo) se guarda junto o, si
/// [action] lanza, no se guarda nada.
typedef RunInTransaction = Future<T> Function<T>(Future<T> Function() action);
