// 🚪 API Pública del módulo Profile
import 'account/di/account_di.dart';
import 'wallet/di/wallet_di.dart';

export 'account/application/use_cases/create_user_use_case.dart';
export 'account/application/use_cases/get_user_already_have_an_account_use_case.dart';
export 'account/domain/dtos/in/create_user_dto.dart';
export 'account/domain/entities/user_entity.dart';
export 'account/presentation/constants/account_keys.dart';
export 'account/presentation/widgets/user_name_field.dart';
export 'wallet/application/use_cases/add_coins_use_case.dart';
export 'wallet/application/use_cases/deduct_coins_use_case.dart';
export 'wallet/di/wallet_di.dart'
    show addCoinsActionName, deductCoinsActionName;
export 'wallet/domain/dtos/in/user_amount_dto.dart';
export 'wallet/presentation/widgets/coin_balance_chip.dart';

/// Registra en `sl` las features del módulo.
void registerProfileModule() {
  initAccountDi();
  initWalletDi();
}
