import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

const String _runningSessionTable = 'RunningSession';

void main() {
  useTestDependencies();

  ExecuteRecordEarnedCoinsUseCase recordEarnedCoins() =>
      sl<ExecuteRecordEarnedCoinsUseCase>(
        instanceName: recordEarnedCoinsActionName,
      );

  final DateTime startedAt = DateTime.utc(2026, 12, 19, 7);

  /// Una carrera de 15 minutos ya finalizada y guardada.
  Future<AppUuid> seedFinishedRun() async {
    final user = await seedUser();
    final ActiveRunSession active =
        await sl<ExecuteStartRunSessionUseCase>(
          instanceName: startRunSessionActionName,
        )({
          StartRunSessionDto.userIdKey: user.id.value,
          StartRunSessionDto.startedAtKey: startedAt,
        });
    await sl<ExecuteFinishRunSessionUseCase>()({
      RunSessionActionDto.tappedAtKey: startedAt.add(
        const Duration(minutes: 15),
      ),
    });

    return active.id;
  }

  Future<int?> readEarnedCoins(AppUuid sessionId) async {
    final rows = await sl<LocalDbClient>().query(
      _runningSessionTable,
      conditions: (where: 'sessionId = ?', whereArgs: [sessionId.value]),
      limit: 1,
    );

    return rows.isEmpty ? null : rows.single['earnedCoins'] as int;
  }

  Map<String, Object?> coinsFor(AppUuid sessionId, Object? earnedCoins) => {
    RecordEarnedCoinsDto.sessionIdKey: sessionId.value,
    RecordEarnedCoinsDto.earnedCoinsKey: earnedCoins,
  };

  group('RecordEarnedCoins', () {
    test('records the coins in the finished run', () async {
      final sessionId = await seedFinishedRun();

      await recordEarnedCoins()(coinsFor(sessionId, 100));

      expect(await readEarnedCoins(sessionId), 100);
    });

    test('a retry with the same value does not add the coins twice', () async {
      final sessionId = await seedFinishedRun();

      await recordEarnedCoins()(coinsFor(sessionId, 100));
      await recordEarnedCoins()(coinsFor(sessionId, 100));

      expect(await readEarnedCoins(sessionId), 100);
    });

    test('accepts zero coins', () async {
      final sessionId = await seedFinishedRun();

      await recordEarnedCoins()(coinsFor(sessionId, 0));

      expect(await readEarnedCoins(sessionId), 0);
    });

    test('rejects a run that does not exist', () async {
      await expectLater(
        recordEarnedCoins()(coinsFor(generateUuidV4(), 100)),
        throwsCustomError(kErrorCodes.notFound),
      );
    });

    test('rejects negative coins', () async {
      final sessionId = await seedFinishedRun();

      await expectLater(
        recordEarnedCoins()(coinsFor(sessionId, -5)),
        throwsValidationError(RecordEarnedCoinsDto.earnedCoinsKey),
      );
      expect(await readEarnedCoins(sessionId), 0);
    });

    test('rejects coins that are not a whole number', () async {
      final sessionId = await seedFinishedRun();

      await expectLater(
        recordEarnedCoins()(coinsFor(sessionId, '100')),
        throwsValidationError(RecordEarnedCoinsDto.earnedCoinsKey),
      );
      await expectLater(
        recordEarnedCoins()(coinsFor(sessionId, 2.5)),
        throwsValidationError(RecordEarnedCoinsDto.earnedCoinsKey),
      );
    });

    test('rejects an invalid session id', () async {
      await expectLater(
        recordEarnedCoins()({
          RecordEarnedCoinsDto.sessionIdKey: 'not-a-uuid',
          RecordEarnedCoinsDto.earnedCoinsKey: 100,
        }),
        throwsValidationError(RecordEarnedCoinsDto.sessionIdKey),
      );
    });
  });
}
