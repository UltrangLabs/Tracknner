import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/infrastructure/database/migrations/gamification/create_run_reward_table_migration.dart';
import 'package:running/core/infrastructure/database/migrations/migration_runner.dart';
import 'package:running/core/infrastructure/database/migrations/profile/create_user_table_migration.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String _userId = 'user-1';

Map<String, Object?> _rewardRow({
  required String rewardId,
  String sessionId = 'session-1',
  int grantedCoins = 100,
}) => {
  'rewardId': rewardId,
  'sessionId': sessionId,
  'userId': _userId,
  'rewardDate': '2026-12-26',
  'rewardedAt': '2026-12-26T12:00:00.000Z',
  'rewardedActiveSeconds': 900,
  'timeCoins': 30,
  'missionCoins': 70,
  'bonusCoins': 0,
  'grantedCoins': grantedCoins,
  'missionAccomplished': 1,
};

void main() {
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await MigrationRunner(
      migrations: [CreateUserTableMigration(), CreateRunRewardTableMigration()],
    ).run(db);
    await db.insert('User', {'userId': _userId, 'name': 'Ana'});
  });

  tearDown(() => db.close());

  group('CreateRunRewardTableMigration', () {
    test('saves the reward of a run', () async {
      await db.insert('RunReward', _rewardRow(rewardId: 'reward-1'));

      final rows = await db.query('RunReward');
      expect(rows.single['grantedCoins'], 100);
      expect(rows.single['missionAccomplished'], 1);
    });

    test('rejects a second reward for the same run', () async {
      await db.insert('RunReward', _rewardRow(rewardId: 'reward-1'));

      await expectLater(
        db.insert('RunReward', _rewardRow(rewardId: 'reward-2')),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('rejects negative coins', () async {
      await expectLater(
        db.insert(
          'RunReward',
          _rewardRow(rewardId: 'reward-1', grantedCoins: -1),
        ),
        throwsA(isA<DatabaseException>()),
      );
    });
  });
}
