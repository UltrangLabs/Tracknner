import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/infrastructure/database/migrations/gamification/add_daily_mission_difficulty_migration.dart';
import 'package:running/core/infrastructure/database/migrations/gamification/create_daily_mission_table_migration.dart';
import 'package:running/core/infrastructure/database/migrations/migration_runner.dart';
import 'package:running/core/infrastructure/database/migrations/profile/create_user_table_migration.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String _userId = 'user-1';
const String _assignedDate = '2026-12-26';

Map<String, Object?> _missionRow(String missionId) => {
  'missionId': missionId,
  'userId': _userId,
  'assignedDate': _assignedDate,
  'targetDurationSeconds': 900,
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
      migrations: [
        CreateUserTableMigration(),
        CreateDailyMissionTableMigration(),
      ],
    ).run(db);
    await db.insert('User', {'userId': _userId, 'name': 'Ana'});
  });

  tearDown(() => db.close());

  Future<void> applyMigration() => MigrationRunner(
    migrations: [
      CreateUserTableMigration(),
      CreateDailyMissionTableMigration(),
      AddDailyMissionDifficultyMigration(),
    ],
  ).run(db);

  group('AddDailyMissionDifficultyMigration', () {
    test('gives existing missions the easy defaults', () async {
      await db.insert('DailyMission', _missionRow('mission-1'));

      await applyMigration();

      final rows = await db.query('DailyMission');
      expect(rows.single['difficulty'], 'easy');
      expect(rows.single['goalType'], 'activeTime');
      expect(rows.single['rewardCoins'], 70);
    });

    test('rejects a second mission for the same user and day', () async {
      await applyMigration();
      await db.insert('DailyMission', _missionRow('mission-1'));

      await expectLater(
        db.insert('DailyMission', _missionRow('mission-2')),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('allows a mission for the same user on another day', () async {
      await applyMigration();
      await db.insert('DailyMission', _missionRow('mission-1'));

      await db.insert('DailyMission', {
        ..._missionRow('mission-2'),
        'assignedDate': '2026-12-27',
      });

      expect(await db.query('DailyMission'), hasLength(2));
    });
  });
}
