import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../../../../helpers/seeders.dart';
import '../../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  final DateTime monday = DateTime.utc(2026, 12, 14, 7);
  late RunDetailController controller;

  setUp(() => controller = sl<RunDetailController>());
  tearDown(() => controller.dispose());

  group('RunDetailController', () {
    test('loads the run of the route', () async {
      final user = await seedUser();
      final run = await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 25),
        earnedCoins: 30,
      );

      await controller.load(run.id.value);

      expect(controller.data?.id, run.id);
      expect(controller.data?.earnedCoins, 30);
      expect(controller.failureMessage, isNull);
    });

    test('explains when the run does not exist', () async {
      await controller.load(generateUuidV4().value);

      expect(controller.data, isNull);
      expect(controller.failureMessage, 'No encontramos esa carrera');
    });

    test('explains when the id of the route is invalid', () async {
      await controller.load('not-a-uuid');

      expect(controller.data, isNull);
      expect(controller.failureMessage, 'Parámetro inválido');
    });

    test('retries the same run', () async {
      final user = await seedUser();
      final run = await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 25),
      );
      await controller.load(run.id.value);

      await controller.retry();

      expect(controller.data?.id, run.id);
    });
  });
}
