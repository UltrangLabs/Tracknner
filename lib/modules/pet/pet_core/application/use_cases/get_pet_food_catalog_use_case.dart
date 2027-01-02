import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../domain/entities/pet_food.dart';
import '../../domain/repositories/pet_food_catalog.dart';

typedef ExecuteGetPetFoodCatalogUseCase = Future<List<PetFood>> Function(
  NoParams params,
);

/// Todo el catálogo de comida, disponible o no, para la tienda de la
/// pantalla «Mascota»: lo no disponible se muestra como «Próximamente».
class GetPetFoodCatalogUseCase
    implements UseCaseStructure<List<PetFood>, NoParams> {
  final PetFoodCatalog _petFoodCatalog;

  GetPetFoodCatalogUseCase({required this._petFoodCatalog});

  @override
  Future<List<PetFood>> execute(NoParams params) {
    return _petFoodCatalog.allFoods();
  }
}
