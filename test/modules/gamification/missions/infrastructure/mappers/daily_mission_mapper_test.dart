import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/gamification/missions/domain/entities/daily_mission.dart';
import 'package:running/modules/gamification/missions/domain/entities/daily_mission_status.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_difficulty.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_goal.dart';
import 'package:running/modules/gamification/missions/infrastructure/mappers/daily_mission_mapper.dart';

import '../../../../../helpers/custom_error_matchers.dart';
import '../../../../../helpers/fake_error_logger.dart';

void main() {
  late FakeErrorLogger errorLogger;
  late DailyMissionMapperImpl mapper;

  final DailyMission mission = DailyMission(
    id: AppUuid('mission-id'),
    userId: AppUuid('user-id'),
    assignedDate: '2026-12-26',
    difficulty: MissionDifficulty.medium,
    goal: const ActiveTimeGoal(targetDuration: Duration(minutes: 25)),
    rewardCoins: 100,
    status: DailyMissionStatus.completed,
  );

  setUp(() {
    errorLogger = FakeErrorLogger();
    mapper = DailyMissionMapperImpl(errorLogger: errorLogger);
  });

  group('DailyMissionMapperImpl', () {
    test('writes the mission as a DailyMission row', () {
      expect(mapper.fromDailyMissionToDb(mission), {
        'missionId': 'mission-id',
        'userId': 'user-id',
        'assignedDate': '2026-12-26',
        'difficulty': 'medium',
        'rewardCoins': 100,
        'isCompleted': 1,
        'goalType': 'activeTime',
        'targetDurationSeconds': 1500,
      });
    });

    test('reads back the same mission', () {
      final DailyMission read = mapper.fromDbToDailyMission(
        mapper.fromDailyMissionToDb(mission),
      );

      expect(read.id, mission.id);
      expect(read.userId, mission.userId);
      expect(read.assignedDate, mission.assignedDate);
      expect(read.difficulty, MissionDifficulty.medium);
      expect(read.rewardCoins, 100);
      expect(read.status, DailyMissionStatus.completed);
      expect(
        read.goal,
        isA<ActiveTimeGoal>().having(
          (goal) => goal.targetDuration,
          'targetDuration',
          const Duration(minutes: 25),
        ),
      );
    });

    test('an unknown difficulty is logged and shown as a safe error', () {
      final row = {
        ...mapper.fromDailyMissionToDb(mission),
        'difficulty': 'legendary',
      };

      expect(
        () => mapper.fromDbToDailyMission(row),
        throwsCustomError(kErrorCodes.internalServer),
      );
      expect(errorLogger.records, hasLength(1));
    });

    test('an unknown goal type is logged and shown as a safe error', () {
      final row = {
        ...mapper.fromDailyMissionToDb(mission),
        'goalType': 'distance',
      };

      expect(
        () => mapper.fromDbToDailyMission(row),
        throwsCustomError(kErrorCodes.internalServer),
      );
      expect(errorLogger.records, hasLength(1));
    });
  });
}
