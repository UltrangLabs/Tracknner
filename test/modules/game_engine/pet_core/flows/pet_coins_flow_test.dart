import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/modules/game_engine/game_engine_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/database_reader.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  ExecuteAddCoinsUseCase addCoins() =>
      sl<ExecuteAddCoinsUseCase>(instanceName: addCoinsActionName);
  ExecuteDeductCoinsUseCase deductCoins() =>
      sl<ExecuteDeductCoinsUseCase>(instanceName: deductCoinsActionName);

  group('AddCoins', () {
    test('adds the amount and persists the new balance', () async {
      final user = await seedUser(virtualCoins: 30);

      final balance = await addCoins()({'userId': user.id.value, 'amount': 20});

      expect(balance, 50);
      expect((await readUserById(user.id))?.virtualCoins, 50);
    });

    test('rejects a non-positive amount', () async {
      final user = await seedUser(virtualCoins: 30);

      await expectLater(
        addCoins()({'userId': user.id.value, 'amount': 0}),
        throwsValidationError('amount'),
      );
      await expectLater(
        addCoins()({'userId': user.id.value, 'amount': -10}),
        throwsValidationError('amount'),
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });

    test('fails when the user does not exist', () async {
      await expectLater(
        addCoins()({'userId': generateUuidV4().value, 'amount': 10}),
        throwsCustomError(kErrorCodes.notFound),
      );
    });
  });

  group('DeductCoins', () {
    test('deducts the amount and persists the new balance', () async {
      final user = await seedUser(virtualCoins: 100);

      final balance = await deductCoins()({
        'userId': user.id.value,
        'amount': 25,
      });

      expect(balance, 75);
      expect((await readUserById(user.id))?.virtualCoins, 75);
    });

    test('allows deducting the exact balance down to zero', () async {
      final user = await seedUser(virtualCoins: 30);

      final balance = await deductCoins()({
        'userId': user.id.value,
        'amount': 30,
      });

      expect(balance, 0);
      expect((await readUserById(user.id))?.virtualCoins, 0);
    });

    test('rejects a non-positive amount', () async {
      final user = await seedUser(virtualCoins: 30);

      await expectLater(
        deductCoins()({'userId': user.id.value, 'amount': 0}),
        throwsValidationError('amount'),
      );
      await expectLater(
        deductCoins()({'userId': user.id.value, 'amount': -5}),
        throwsValidationError('amount'),
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });

    test('rejects a deduction greater than the balance', () async {
      final user = await seedUser(virtualCoins: 30);

      await expectLater(
        deductCoins()({'userId': user.id.value, 'amount': 31}),
        throwsCustomError(kErrorCodes.conflict),
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });
  });
}
