import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/gamification/missions/domain/entities/daily_mission.dart';
import 'package:running/modules/gamification/missions/domain/entities/daily_mission_status.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_difficulty.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_goal.dart';
import 'package:running/modules/gamification/missions/domain/factories/daily_mission_factory.dart';
import 'package:running/modules/gamification/missions/domain/factories/pet_level_daily_mission_factory.dart';

void main() {
  const DailyMissionFactory factory = PetLevelDailyMissionFactory();

  DailyMission createForLevel(int petLevel) {
    return factory.create(
      MissionCreationContext(
        missionId: AppUuid('mission-id'),
        userId: AppUuid('user-id'),
        assignedDate: '2026-12-26',
        petLevel: petLevel,
      ),
    );
  }

  group('PetLevelDailyMissionFactory', () {
    test('creates a pending mission for the given user and day', () {
      final DailyMission mission = createForLevel(1);

      expect(mission.id, AppUuid('mission-id'));
      expect(mission.userId, AppUuid('user-id'));
      expect(mission.assignedDate, '2026-12-26');
      expect(mission.status, DailyMissionStatus.pending);
      expect(mission.isCompleted, isFalse);
    });

    final cases = [
      (level: 1, difficulty: MissionDifficulty.easy, minutes: 15, coins: 70),
      (level: 5, difficulty: MissionDifficulty.medium, minutes: 25, coins: 100),
      (level: 15, difficulty: MissionDifficulty.hard, minutes: 40, coins: 140),
    ];

    for (final expected in cases) {
      test('pet level ${expected.level} gets a ${expected.minutes} min mission '
          'worth ${expected.coins} coins', () {
        final DailyMission mission = createForLevel(expected.level);

        expect(mission.difficulty, expected.difficulty);
        expect(mission.rewardCoins, expected.coins);
        expect(
          mission.goal,
          isA<ActiveTimeGoal>().having(
            (goal) => goal.targetDuration,
            'targetDuration',
            Duration(minutes: expected.minutes),
          ),
        );
      });
    }
  });
}
