import '../../interfaces/database_migration.dart';

/// Tramos de la línea de tiempo de una carrera, en curso o finalizada.
///
/// `sessionId` no tiene clave foránea porque la sesión vive primero en
/// `ActiveRunSession` y, al finalizar, en `RunningSession`. `type` no tiene
/// `CHECK` para poder agregar tipos de tramo sin recrear la tabla; lo valida
/// el mapper. `endedAt` nulo indica el tramo abierto.
class CreateRunSessionSegmentTableMigration implements DatabaseMigration {
  @override
  String get id => 'activity.tracking.003';

  @override
  Future<void> up(MigrationExecutor executor) {
    return executor.execute('''
    CREATE TABLE IF NOT EXISTS RunSessionSegment (
      sessionId TEXT NOT NULL,
      position INTEGER NOT NULL,
      type TEXT NOT NULL,
      startedAt DATETIME NOT NULL,
      endedAt DATETIME,
      PRIMARY KEY (sessionId, position)
    )
  ''');
  }
}
