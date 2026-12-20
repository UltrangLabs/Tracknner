import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/game_engine/game_engine_module.dart';

void main() {
  group('requiredExperienceFor', () {
    test('follows 100 + (N - 1) * 50', () {
      expect(requiredExperienceFor(1), 100);
      expect(requiredExperienceFor(2), 150);
      expect(requiredExperienceFor(5), 300);
      expect(requiredExperienceFor(29), 1500);
    });
  });

  group('isMaxLevel', () {
    test('is true only from level 30', () {
      expect(isMaxLevel(29), isFalse);
      expect(isMaxLevel(30), isTrue);
    });
  });

  group('applyExperience', () {
    test('accumulates experience without leveling up', () {
      final progress = applyExperience(
        level: 1,
        experience: 20,
        gainedExperience: 50,
      );

      expect(progress, (level: 1, experience: 70, levelsGained: 0));
    });

    test('levels up exactly when reaching the requirement', () {
      final progress = applyExperience(
        level: 1,
        experience: 0,
        gainedExperience: 100,
      );

      expect(progress, (level: 2, experience: 0, levelsGained: 1));
    });

    test('levels up and keeps the remainder', () {
      final progress = applyExperience(
        level: 1,
        experience: 80,
        gainedExperience: 50,
      );

      expect(progress, (level: 2, experience: 30, levelsGained: 1));
    });

    test('levels up several times in a single call', () {
      // 300 = 100 (nivel 1 → 2) + 150 (nivel 2 → 3) + 50 de remanente.
      final progress = applyExperience(
        level: 1,
        experience: 0,
        gainedExperience: 300,
      );

      expect(progress, (level: 3, experience: 50, levelsGained: 2));
    });

    test('reaches level 30 with the total accumulated experience', () {
      // XP total hasta el nivel N: 25 * (N - 1) * (N + 2) = 23200 para N = 30.
      final atMax = applyExperience(
        level: 1,
        experience: 0,
        gainedExperience: 23200,
      );
      final justBelowMax = applyExperience(
        level: 1,
        experience: 0,
        gainedExperience: 23199,
      );

      expect(atMax, (level: 30, experience: 0, levelsGained: 29));
      expect(justBelowMax, (level: 29, experience: 1499, levelsGained: 28));
    });

    test('stops at the max level and resets the experience', () {
      final progress = applyExperience(
        level: 29,
        experience: 1490,
        gainedExperience: 100000,
      );

      expect(progress, (level: 30, experience: 0, levelsGained: 1));
    });

    test('ignores experience gained at the max level', () {
      final progress = applyExperience(
        level: 30,
        experience: 0,
        gainedExperience: 500,
      );

      expect(progress, (level: 30, experience: 0, levelsGained: 0));
    });

    test('normalizes progress saved with the previous formula', () {
      // Nivel 2 con 180 XP supera el requisito actual (150).
      final progress = applyExperience(
        level: 2,
        experience: 180,
        gainedExperience: 10,
      );

      expect(progress, (level: 3, experience: 40, levelsGained: 1));
    });
  });
}
