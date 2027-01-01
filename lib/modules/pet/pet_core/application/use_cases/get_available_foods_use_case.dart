import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../domain/entities/pet_food.dart';
import '../../domain/repositories/pet_food_catalog.dart';

typedef ExecuteGetAvailableFoodsUseCase = Future<List<PetFood>> Function(
  NoParams params,
);

/// Las comidas que se pueden dar hoy, en el orden de la tienda.
class GetAvailableFoodsUseCase
    implements UseCaseStructure<List<PetFood>, NoParams> {
  final PetFoodCatalog _petFoodCatalog;

  GetAvailableFoodsUseCase({required this._petFoodCatalog});

  @override
  Future<List<PetFood>> execute(NoParams params) {
    return _petFoodCatalog.availableFoods();
  }
}
