typedef SeedScenario = Future<void> Function();

/// Estado de la base de dev que se carga con `make dev SCENARIO=<id>`.
class DevScenario {
  /// `<tema>.<escenario>` en kebab-case (ej. `pet-progression.max-level`).
  final String id;

  /// Issue de GitHub que originó el escenario.
  final int ticket;

  final String description;
  final SeedScenario seed;

  const DevScenario({
    required this.id,
    required this.ticket,
    required this.description,
    required this.seed,
  });
}
