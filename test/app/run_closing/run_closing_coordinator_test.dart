import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/run_closing/run_closing_coordinator.dart';
import 'package:running/app/run_companion/services/user_pet_loader.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/error_logger.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../helpers/fake_error_logger.dart';
import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  final DateTime startedAt = DateTime.utc(2026, 12, 19, 7);
  late FakeErrorLogger errorLogger;

  setUp(() => errorLogger = FakeErrorLogger());

  RunClosingCoordinator createCoordinator({
    ExecuteRecordRunPetUseCase? recordRunPetAction,
  }) {
    return RunClosingCoordinator(
      userPetLoader: UserPetLoader(
        getUserAction: sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>(),
        ensureUserPetAction: sl<ExecuteEnsureUserPetUseCase>(),
      ),
      recordRunPetAction:
          recordRunPetAction ??
          sl<ExecuteRecordRunPetUseCase>(instanceName: recordRunPetActionName),
      errorLogger: errorLogger,
    );
  }

  /// Inicia y termina una carrera de 15 minutos con los casos de uso reales.
  Future<RunSession> finishRun(User owner) async {
    await sl<ExecuteStartRunSessionUseCase>(
      instanceName: startRunSessionActionName,
    )({
      StartRunSessionDto.userIdKey: owner.id.value,
      StartRunSessionDto.startedAtKey: startedAt,
    });

    return sl<ExecuteFinishRunSessionUseCase>()({
      RunSessionActionDto.tappedAtKey: startedAt.add(
        const Duration(minutes: 15),
      ),
    });
  }

  Future<RunRecord> readRun(RunSession run) {
    return sl<ExecuteGetRunDetailUseCase>()({
      GetRunDetailDto.sessionIdKey: run.id.value,
    });
  }

  group('RunClosingCoordinator', () {
    test('records the pet of the user in the finished run', () async {
      final user = await seedUser();
      final Pet pet = await seedPet(owner: user);
      final run = await finishRun(user);

      await createCoordinator().completeRun(run);

      expect((await readRun(run)).petId, pet.id);
      expect(errorLogger.records, isEmpty);
    });

    test('logs a failure and keeps the run without a pet', () async {
      final user = await seedUser();
      await seedPet(owner: user);
      final run = await finishRun(user);
      final CustomError failure = CustomError.internalServer(path: 'test');

      await createCoordinator(recordRunPetAction: (_) async => throw failure)
          .completeRun(run);

      expect((await readRun(run)).petId, isNull);
      expect(errorLogger.records.single.error, failure);
      expect(errorLogger.records.single.source, ErrorSource.runClosing);
    });
  });
}
