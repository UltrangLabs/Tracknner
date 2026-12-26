import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

const String _runningSessionTable = 'RunningSession';

void main() {
  useTestDependencies();

  ExecuteRecordRunPetUseCase recordRunPet() =>
      sl<ExecuteRecordRunPetUseCase>(instanceName: recordRunPetActionName);

  final DateTime startedAt = DateTime.utc(2026, 12, 19, 7);

  /// Una carrera de 15 minutos ya finalizada y guardada, sin mascota.
  Future<AppUuid> seedFinishedRun(User owner) async {
    final ActiveRunSession active =
        await sl<ExecuteStartRunSessionUseCase>(
          instanceName: startRunSessionActionName,
        )({
          StartRunSessionDto.userIdKey: owner.id.value,
          StartRunSessionDto.startedAtKey: startedAt,
        });
    await sl<ExecuteFinishRunSessionUseCase>()({
      RunSessionActionDto.tappedAtKey: startedAt.add(
        const Duration(minutes: 15),
      ),
    });

    return active.id;
  }

  Future<({String? petId, int isAccompaniedByPet})> readRunPet(
    AppUuid sessionId,
  ) async {
    final rows = await sl<LocalDbClient>().query(
      _runningSessionTable,
      conditions: (where: 'sessionId = ?', whereArgs: [sessionId.value]),
      limit: 1,
    );

    return (
      petId: rows.single['petId'] as String?,
      isAccompaniedByPet: rows.single['isAccompaniedByPet'] as int,
    );
  }

  Map<String, Object?> petFor(AppUuid sessionId, AppUuid petId) => {
    RecordRunPetDto.sessionIdKey: sessionId.value,
    RecordRunPetDto.petIdKey: petId.value,
  };

  group('RecordRunPet', () {
    test('a finished run starts without a pet', () async {
      final user = await seedUser();
      final sessionId = await seedFinishedRun(user);

      final run = await readRunPet(sessionId);

      expect(run.petId, isNull);
      expect(run.isAccompaniedByPet, 0);
    });

    test('records the pet of the owner in the finished run', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user);
      final sessionId = await seedFinishedRun(user);

      await recordRunPet()(petFor(sessionId, pet.id));

      final run = await readRunPet(sessionId);
      expect(run.petId, pet.id.value);
      expect(run.isAccompaniedByPet, 1);
    });

    test('the history shows the pet of the run', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user);
      final sessionId = await seedFinishedRun(user);

      await recordRunPet()(petFor(sessionId, pet.id));

      final RunRecord record = await sl<ExecuteGetRunDetailUseCase>()({
        GetRunDetailDto.sessionIdKey: sessionId.value,
      });
      expect(record.petId, pet.id);
    });

    test('a retry leaves the same pet', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user);
      final sessionId = await seedFinishedRun(user);

      await recordRunPet()(petFor(sessionId, pet.id));
      await recordRunPet()(petFor(sessionId, pet.id));

      expect((await readRunPet(sessionId)).petId, pet.id.value);
    });

    test('rejects a run that does not exist', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user);

      await expectLater(
        recordRunPet()(petFor(generateUuidV4(), pet.id)),
        throwsCustomError(kErrorCodes.notFound),
      );
    });

    test('rejects a pet that does not exist', () async {
      final user = await seedUser();
      final sessionId = await seedFinishedRun(user);

      await expectLater(
        recordRunPet()(petFor(sessionId, generateUuidV4())),
        throwsCustomError(kErrorCodes.notFound),
      );
      expect((await readRunPet(sessionId)).petId, isNull);
    });

    test('rejects the pet of another user', () async {
      final owner = await seedUser();
      final otherUser = await seedUser();
      final otherPet = await seedPet(owner: otherUser);
      final sessionId = await seedFinishedRun(owner);

      await expectLater(
        recordRunPet()(petFor(sessionId, otherPet.id)),
        throwsCustomError(kErrorCodes.notFound),
      );
      expect((await readRunPet(sessionId)).petId, isNull);
    });

    test('rejects invalid ids', () async {
      await expectLater(
        recordRunPet()({
          RecordRunPetDto.sessionIdKey: 'not-a-uuid',
          RecordRunPetDto.petIdKey: generateUuidV4().value,
        }),
        throwsValidationError(RecordRunPetDto.sessionIdKey),
      );
      await expectLater(
        recordRunPet()({
          RecordRunPetDto.sessionIdKey: generateUuidV4().value,
          RecordRunPetDto.petIdKey: 'not-a-uuid',
        }),
        throwsValidationError(RecordRunPetDto.petIdKey),
      );
    });
  });
}
