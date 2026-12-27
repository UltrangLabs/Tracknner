import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/database/run_in_transaction.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../helpers/database_reader.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

const String _userTable = 'User';

Map<String, Object?> _userRow(String userId) => {
  'userId': userId,
  'name': 'Ana',
};

void main() {
  useTestDependencies();

  LocalDbClient dbClient() => sl<LocalDbClient>();
  RunInTransaction runInTransaction() => sl<RunInTransaction>();

  Future<List<String>> readUserIds() async {
    final rows = await dbClient().query(_userTable, orderBy: 'userId ASC');

    return rows.map((row) => row['userId'] as String).toList();
  }

  group('runInSharedTransaction', () {
    test('saves together what the database client writes inside', () async {
      await runInTransaction()(() async {
        await dbClient().insert(_userTable, _userRow('user-1'));
        await dbClient().insert(_userTable, _userRow('user-2'));
      });

      expect(await readUserIds(), ['user-1', 'user-2']);
    });

    test('reads inside see what was written before them', () async {
      final List<String> seenInside = await runInTransaction()(() async {
        await dbClient().insert(_userTable, _userRow('user-1'));

        return readUserIds();
      });

      expect(seenInside, ['user-1']);
    });

    test('rolls back every write when the action throws', () async {
      await expectLater(
        runInTransaction()(() async {
          await dbClient().insert(_userTable, _userRow('user-1'));
          throw StateError('a later step failed');
        }),
        throwsStateError,
      );

      expect(await readUserIds(), isEmpty);
    });

    test(
      'a transaction opened inside joins it and rolls back with it',
      () async {
        await expectLater(
          runInTransaction()(() async {
            await dbClient().transaction(
              (txn) => txn.insert(_userTable, _userRow('user-1')),
            );
            throw StateError('a later step failed');
          }),
          throwsStateError,
        );

        expect(await readUserIds(), isEmpty);
      },
    );

    test('a shared transaction opened inside joins the outer one', () async {
      await expectLater(
        runInTransaction()(() async {
          await runInTransaction()(
            () => dbClient().insert(_userTable, _userRow('user-1')),
          );
          throw StateError('a later step failed');
        }),
        throwsStateError,
      );

      expect(await readUserIds(), isEmpty);
    });

    test('rolls back the coins another module added inside', () async {
      final User user = await seedUser(virtualCoins: 30);

      await expectLater(
        runInTransaction()(() async {
          await sl<ExecuteAddCoinsUseCase>(instanceName: addCoinsActionName)({
            UserAmountDto.userIdKey: user.id.value,
            UserAmountDto.amountKey: 100,
          });
          throw StateError('a later step failed');
        }),
        throwsStateError,
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });

    test('a transaction outside keeps working as before', () async {
      await dbClient().transaction(
        (txn) => txn.insert(_userTable, _userRow('user-1')),
      );

      expect(await readUserIds(), ['user-1']);
    });
  });
}
