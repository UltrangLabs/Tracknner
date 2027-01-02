import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_difficulty.dart';
import 'package:running/modules/gamification/missions/domain/services/mission_difficulty_policy.dart';

void main() {
  group('missionDifficultyForPetLevel', () {
    final Map<int, MissionDifficulty> expectedByLevel = {
      1: MissionDifficulty.easy,
      4: MissionDifficulty.easy,
      5: MissionDifficulty.medium,
      14: MissionDifficulty.medium,
      15: MissionDifficulty.hard,
      30: MissionDifficulty.hard,
    };

    for (final MapEntry(key: level, value: difficulty)
        in expectedByLevel.entries) {
      test('pet level $level gives a ${difficulty.name} mission', () {
        expect(missionDifficultyForPetLevel(level), difficulty);
      });
    }
  });
}
