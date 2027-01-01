import '../../../../../core/domain/database/run_in_transaction.dart';
import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../profile/profile_module.dart' as profile;
import '../../domain/dtos/in/feed_pet_dto.dart';
import '../../domain/dtos/in/user_amount_dto.dart';
import '../../domain/entities/pet.dart';
import '../../domain/entities/pet_food.dart';
import '../../domain/entities/pet_progress.dart';
import '../../domain/repositories/pet_food_catalog.dart';
import '../../domain/repositories/pet_repository.dart';
import '../../domain/services/progression_rules.dart';
import '../dtos/in/feed_pet_dto.dart';
import 'add_experience_use_case.dart';

typedef ExecuteFeedPetUseCase = Future<PetProgress> Function(Unknown rawData);

const String _errorPath = 'pet.pet_core.feed_pet_use_case';

/// Gasta monedas en una comida del catálogo y le suma su XP a la mascota del
/// usuario. Cobrar y sumar XP van en una sola transacción: si algo falla
/// después de cobrar, el saldo vuelve a como estaba.
class FeedPetUseCase implements UseCaseStructure<PetProgress, Unknown> {
  final PetFoodCatalog _petFoodCatalog;
  final PetRepository _petRepository;
  final profile.ExecuteDeductCoinsUseCase _deductCoinsAction;
  final ExecuteAddExperienceUseCase _addExperienceAction;
  final RunInTransaction _runInTransaction;
  final ValidatorFeedPetDto _feedPetValidator;

  FeedPetUseCase({
    required this._petFoodCatalog,
    required this._petRepository,
    required this._deductCoinsAction,
    required this._addExperienceAction,
    required this._runInTransaction,
    required this._feedPetValidator,
  });

  @override
  Future<PetProgress> execute(Unknown rawData) async {
    final FeedPetDto dto = FeedPetDtoImpl.create(
      rawData: rawData,
      validator: _feedPetValidator,
    );
    final PetFood food = await _findAvailableFood(dto.foodId);

    return _runInTransaction(() async {
      await _ensurePetCanGrow(dto.userId);

      await _deductCoinsAction({
        profile.UserAmountDto.userIdKey: dto.userId.value,
        profile.UserAmountDto.amountKey: food.price,
      });

      return _addExperienceAction({
        UserAmountDto.userIdKey: dto.userId.value,
        UserAmountDto.amountKey: food.experience,
      });
    });
  }

  Future<PetFood> _findAvailableFood(String foodId) async {
    final PetFood? food = await _petFoodCatalog.findById(foodId);

    if (food == null) {
      throw CustomError.notFound(
        message: 'No encontramos esa comida',
        path: _errorPath,
      );
    }
    if (!food.isAvailable) {
      throw CustomError.conflict(
        message: 'Esa comida aún no está disponible',
        path: _errorPath,
      );
    }

    return food;
  }

  Future<void> _ensurePetCanGrow(AppUuid userId) async {
    final Pet? pet = await _petRepository.findByUser(userId);

    if (pet == null) {
      throw CustomError.notFound(
        message: 'No encontramos tu mascota',
        path: _errorPath,
      );
    }
    if (isMaxLevel(pet.level)) {
      throw CustomError.conflict(
        message: 'Tu mascota ya está en el nivel máximo',
        path: _errorPath,
      );
    }
  }
}
