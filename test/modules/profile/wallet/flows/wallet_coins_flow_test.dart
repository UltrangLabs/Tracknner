import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/modules/profile/profile_module.dart';
import 'package:running/modules/profile/wallet/domain/dtos/in/user_amount_dto.dart';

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

      final balance = await addCoins()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 20,
      });

      expect(balance, 50);
      expect((await readUserById(user.id))?.virtualCoins, 50);
    });

    test('rejects a non-positive amount', () async {
      final user = await seedUser(virtualCoins: 30);

      await expectLater(
        addCoins()({
          UserAmountDto.userIdKey: user.id.value,
          UserAmountDto.amountKey: 0,
        }),
        throwsValidationError(UserAmountDto.amountKey),
      );
      await expectLater(
        addCoins()({
          UserAmountDto.userIdKey: user.id.value,
          UserAmountDto.amountKey: -10,
        }),
        throwsValidationError(UserAmountDto.amountKey),
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });

    test('fails when the user does not exist', () async {
      await expectLater(
        addCoins()({
          UserAmountDto.userIdKey: generateUuidV4().value,
          UserAmountDto.amountKey: 10,
        }),
        throwsCustomError(kErrorCodes.notFound),
      );
    });
  });

  group('DeductCoins', () {
    test('deducts the amount and persists the new balance', () async {
      final user = await seedUser(virtualCoins: 100);

      final balance = await deductCoins()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 25,
      });

      expect(balance, 75);
      expect((await readUserById(user.id))?.virtualCoins, 75);
    });

    test('allows deducting the exact balance down to zero', () async {
      final user = await seedUser(virtualCoins: 30);

      final balance = await deductCoins()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 30,
      });

      expect(balance, 0);
      expect((await readUserById(user.id))?.virtualCoins, 0);
    });

    test('rejects a non-positive amount', () async {
      final user = await seedUser(virtualCoins: 30);

      await expectLater(
        deductCoins()({
          UserAmountDto.userIdKey: user.id.value,
          UserAmountDto.amountKey: 0,
        }),
        throwsValidationError(UserAmountDto.amountKey),
      );
      await expectLater(
        deductCoins()({
          UserAmountDto.userIdKey: user.id.value,
          UserAmountDto.amountKey: -5,
        }),
        throwsValidationError(UserAmountDto.amountKey),
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });

    test('rejects a deduction greater than the balance', () async {
      final user = await seedUser(virtualCoins: 30);

      await expectLater(
        deductCoins()({
          UserAmountDto.userIdKey: user.id.value,
          UserAmountDto.amountKey: 31,
        }),
        throwsCustomError(kErrorCodes.conflict),
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });
  });
}
