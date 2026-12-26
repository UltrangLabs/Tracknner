import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../../helpers/fake_error_logger.dart';
import '../../../../../helpers/seeders.dart';
import '../../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  final DateTime monday = DateTime.utc(2026, 12, 14, 7);
  late User user;

  setUp(() async {
    user = await seedUser();
  });

  group('RunHistoryController', () {
    test('loads the runs from the newest', () async {
      final older = await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 20),
      );
      final newer = await seedRunSession(
        owner: user,
        startedAt: monday.add(const Duration(days: 1)),
        activeDuration: const Duration(minutes: 30),
      );
      final controller = sl<RunHistoryController>();

      await controller.load();

      expect(controller.data?.map((run) => run.id), [newer.id, older.id]);
      expect(controller.errorMessage, isNull);
      controller.dispose();
    });

    test('loads an empty list without runs', () async {
      final controller = sl<RunHistoryController>();

      await controller.load();

      expect(controller.data, isEmpty);
      controller.dispose();
    });

    test('shows a safe message when loading fails and retries', () async {
      bool fails = true;
      final controller = RunHistoryController(
        getRunHistory: (params) async {
          if (fails) {
            throw CustomError.internalServer(
              message: kUserErrorMessages.storage,
              path: 'test',
            );
          }
          return sl<ExecuteGetRunHistoryUseCase>()(params);
        },
        errorLogger: FakeErrorLogger(),
      );

      await controller.load();
      expect(controller.errorMessage, kUserErrorMessages.storage);

      fails = false;
      await controller.retry();

      expect(controller.errorMessage, isNull);
      expect(controller.data, isEmpty);
      controller.dispose();
    });

    test('keeps the previous list while it loads again', () async {
      await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 20),
      );
      final controller = sl<RunHistoryController>();
      await controller.load();
      final List<int> sizesWhileLoading = [];
      controller.addListener(() {
        if (controller.isLoading) {
          sizesWhileLoading.add(controller.data?.length ?? 0);
        }
      });

      await controller.load();

      expect(sizesWhileLoading, everyElement(1));
      controller.dispose();
    });
  });
}
