import '../../../dev_scenario.dart';
import '../../../primitives/pet/seed_pet.dart';
import '../../../primitives/profile/seed_user.dart';

// Escenarios de la curva de XP y la billetera (issue #12, economy-work.md §7).
const String _topic = 'pet-progression';
const int _ticket = 12;

const List<DevScenario> petProgressionScenarios = [
  DevScenario(
    id: '$_topic.near-level-up',
    ticket: _ticket,
    description: 'Nivel 1, 90/100 XP, 200 monedas: subir un nivel con poca XP',
    seed: _seedNearLevelUp,
  ),
  DevScenario(
    id: '$_topic.multi-level-up',
    ticket: _ticket,
    description: 'Nivel 1, 0 XP, 1000 monedas: subir varios niveles de golpe',
    seed: _seedMultiLevelUp,
  ),
  DevScenario(
    id: '$_topic.near-max-level',
    ticket: _ticket,
    description: 'Nivel 29, 1490/1500 XP, 500 monedas: llegar al nivel máximo',
    seed: _seedNearMaxLevel,
  ),
  DevScenario(
    id: '$_topic.max-level',
    ticket: _ticket,
    description:
        'Nivel 30, 0 XP, 300 monedas: barra en MAX y XP extra ignorada',
    seed: _seedMaxLevel,
  ),
  DevScenario(
    id: '$_topic.low-coins',
    ticket: _ticket,
    description:
        'Nivel 3, 40 XP, 10 monedas: fondos insuficientes al alimentar',
    seed: _seedLowCoins,
  ),
  DevScenario(
    id: '$_topic.legacy-progress',
    ticket: _ticket,
    description:
        'Nivel 2, 180 XP (requisito 150), 200 monedas: barra limitada al 100 %',
    seed: _seedLegacyProgress,
  ),
  DevScenario(
    id: '$_topic.veteran',
    ticket: _ticket,
    description: 'Nivel 10, 300 XP, 2500 monedas: usuario con avance general',
    seed: _seedVeteran,
  ),
];

Future<void> _seedNearLevelUp() =>
    _seedUserWithPet(virtualCoins: 200, level: 1, experience: 90);

Future<void> _seedMultiLevelUp() =>
    _seedUserWithPet(virtualCoins: 1000, level: 1, experience: 0);

Future<void> _seedNearMaxLevel() =>
    _seedUserWithPet(virtualCoins: 500, level: 29, experience: 1490);

Future<void> _seedMaxLevel() =>
    _seedUserWithPet(virtualCoins: 300, level: 30, experience: 0);

Future<void> _seedLowCoins() =>
    _seedUserWithPet(virtualCoins: 10, level: 3, experience: 40);

Future<void> _seedLegacyProgress() =>
    _seedUserWithPet(virtualCoins: 200, level: 2, experience: 180);

Future<void> _seedVeteran() =>
    _seedUserWithPet(virtualCoins: 2500, level: 10, experience: 300);

Future<void> _seedUserWithPet({
  required int virtualCoins,
  required int level,
  required int experience,
}) async {
  final user = await seedDevUser(virtualCoins: virtualCoins);
  await seedDevPet(owner: user, level: level, experience: experience);
}
