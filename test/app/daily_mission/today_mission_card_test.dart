import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/daily_mission/controllers/today_mission_controller.dart';
import 'package:running/app/daily_mission/widgets/today_mission_card.dart';
import 'package:running/app/run_companion/services/user_pet_loader.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../helpers/fake_error_logger.dart';
import '../../modules/gamification/rewards/presentation/reward_fixtures.dart';

class _FakePetLoader implements UserPetLoader {
  final Pet? pet;

  _FakePetLoader(this.pet);

  @override
  Future<Pet?> load() async => pet;
}

void main() {
  late DailyMission mission;
  late int loads;

  final Pet pet = Pet(
    id: AppUuid('pet-id'),
    userId: AppUuid('user-id'),
    name: 'Toby',
    breed: 'Beagle',
    imageAssetName: kAvailablePets.first.imagePath,
    level: 1,
    experience: 0,
  );

  setUp(() {
    mission = missionWith();
    loads = 0;
  });

  Future<void> pumpCard(
    WidgetTester tester, {
    Pet? owner,
    Listenable? signal,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodayMissionCard(
            refreshSignal: signal,
            controllerFactory: () => TodayMissionController(
              userPetLoader: _FakePetLoader(owner),
              getDailyMissionAction: (_) async {
                loads++;
                return mission;
              },
              errorLogger: FakeErrorLogger(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('TodayMissionCard', () {
    testWidgets('shows the pending mission of today', (tester) async {
      await pumpCard(tester, owner: pet);

      expect(find.byKey(TodayMissionKeys.card), findsOneWidget);
      expect(find.text('MISIÓN DIARIA'), findsOneWidget);
      expect(find.text('Objetivo de hoy: Corre 15 minutos'), findsOneWidget);
    });

    testWidgets('shows the mission as completed', (tester) async {
      mission = missionWith(status: DailyMissionStatus.completed);

      await pumpCard(tester, owner: pet);

      expect(find.text('MISIÓN CUMPLIDA'), findsOneWidget);
    });

    testWidgets('loads again when a run is closed', (tester) async {
      final signal = ValueNotifier<int>(0);
      await pumpCard(tester, owner: pet, signal: signal);
      expect(find.text('MISIÓN DIARIA'), findsOneWidget);

      mission = missionWith(status: DailyMissionStatus.completed);
      signal.value++;
      await tester.pump();
      await tester.pump();

      expect(loads, 2);
      expect(find.text('MISIÓN CUMPLIDA'), findsOneWidget);
    });

    testWidgets('without an account shows nothing', (tester) async {
      await pumpCard(tester);

      expect(find.byKey(TodayMissionKeys.card), findsNothing);
      expect(loads, 0);
    });
  });
}
