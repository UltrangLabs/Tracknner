/// Runs the SQL of a migration without exposing the database driver.
abstract class MigrationExecutor {
  Future<void> execute(String sql);
}

/// One change to the database schema, owned by a feature.
///
/// [id] follows `<module>.<feature>.<nnn>` (for example `pet.pet_core.002`) and
/// never changes once the migration has been released.
abstract class DatabaseMigration {
  String get id;

  Future<void> up(MigrationExecutor executor);
}
