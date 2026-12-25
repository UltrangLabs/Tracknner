import '../../../../core/di/injection_container.dart';
import '../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../application/use_cases/add_coins_use_case.dart';
import '../application/use_cases/deduct_coins_use_case.dart';
import '../application/validators/schemas/user_amount_schema.dart';
import '../domain/dtos/in/user_amount_dto.dart';
import '../infrastructure/datasources/wallet_local_datasource.dart';
import '../infrastructure/repositories/wallet_repository_impl.dart';

// Sumar y restar monedas comparten firma (Future<int> Function(Unknown)), por
// lo que GetIt los distingue mediante instanceName.
const String addCoinsActionName = 'addCoinsAction';
const String deductCoinsActionName = 'deductCoinsAction';

void initWalletDi() {
  //* DB
  late final dbClient = sl.get<LocalDbClient>();

  //* Schemas
  late final userAmountValidateSchema = UserAmountValidateSchema();

  //* Validators
  late final userAmountValidator = ValidatorAdapter<UserAmountDto>(
    userAmountValidateSchema,
  );

  //* Datasources
  late final walletDatasource = WalletLocalDatasource(dbClient: dbClient);

  //* Repositories
  late final walletRepository = WalletRepositoryImpl(
    walletDatasource: walletDatasource,
  );

  //* Use Cases
  late final addCoins = AddCoinsUseCase(
    walletRepository: walletRepository,
    userAmountValidator: userAmountValidator,
  );
  late final deductCoins = DeductCoinsUseCase(
    walletRepository: walletRepository,
    userAmountValidator: userAmountValidator,
  );

  //* Actions
  sl.registerLazySingleton<ExecuteAddCoinsUseCase>(
    () => addCoins.execute,
    instanceName: addCoinsActionName,
  );
  sl.registerLazySingleton<ExecuteDeductCoinsUseCase>(
    () => deductCoins.execute,
    instanceName: deductCoinsActionName,
  );
}
