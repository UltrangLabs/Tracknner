import '../../../dev_scenario.dart';
import '../../../primitives/activity/seed_run_session.dart';
import '../../../primitives/pet/seed_pet.dart';
import '../../../primitives/profile/seed_user.dart';

// Escenarios del historial de carreras (issue #38).
const String _topic = 'run-history';
const int _ticket = 38;
const int _userCoins = 120;

const List<DevScenario> runHistoryScenarios = [
  DevScenario(
    id: '$_topic.several-runs',
    ticket: _ticket,
    description: '5 carreras de los últimos días, con y sin mascota, pausas y monedas distintas',
    seed: _seedSeveralRuns,
  ),
  DevScenario(
    id: '$_topic.latest-today',
    ticket: _ticket,
    description:
        'Una carrera de 25:00 con mascota de hace 2 h: línea «Última carrera»',
    seed: _seedLatestToday,
  ),
];

typedef _RunSeed = ({
  Duration ago,
  Duration activeDuration,
  Duration pausedDuration,
  int earnedCoins,
  bool withPet,
});

const List<_RunSeed> _severalRuns = [
  (
    ago: Duration(hours: 5),
    activeDuration: Duration(minutes: 32, seconds: 10),
    pausedDuration: Duration(minutes: 3),
    earnedCoins: 40,
    withPet: true,
  ),
  (
    ago: Duration(days: 1, hours: 2),
    activeDuration: Duration(minutes: 18, seconds: 45),
    pausedDuration: Duration.zero,
    earnedCoins: 20,
    withPet: false,
  ),
  (
    ago: Duration(days: 2, hours: 8),
    activeDuration: Duration(hours: 1, minutes: 5),
    pausedDuration: Duration(minutes: 10),
    earnedCoins: 80,
    withPet: true,
  ),
  (
    ago: Duration(days: 4),
    activeDuration: Duration(minutes: 25),
    pausedDuration: Duration(minutes: 1, seconds: 30),
    earnedCoins: 30,
    withPet: true,
  ),
  (
    ago: Duration(days: 7, hours: 3),
    activeDuration: Duration(minutes: 12, seconds: 5),
    pausedDuration: Duration.zero,
    earnedCoins: 0,
    withPet: false,
  ),
];

const _RunSeed _latestToday = (
  ago: Duration(hours: 2),
  activeDuration: Duration(minutes: 25),
  pausedDuration: Duration.zero,
  earnedCoins: 30,
  withPet: true,
);

Future<void> _seedSeveralRuns() => _seedUserWithRuns(_severalRuns);

Future<void> _seedLatestToday() => _seedUserWithRuns(const [_latestToday]);

/// `ago` es cuánto antes de ahora terminó cada carrera.
Future<void> _seedUserWithRuns(List<_RunSeed> runs) async {
  final user = await seedDevUser(virtualCoins: _userCoins);
  final pet = await seedDevPet(owner: user, level: 1, experience: 0);
  final DateTime now = DateTime.now().toUtc();

  for (final run in runs) {
    await seedDevRunSession(
      owner: user,
      startedAt: now.subtract(
        run.ago + run.activeDuration + run.pausedDuration,
      ),
      activeDuration: run.activeDuration,
      pausedDuration: run.pausedDuration,
      earnedCoins: run.earnedCoins,
      pet: run.withPet ? pet : null,
    );
  }
}
