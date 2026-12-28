import '../../domain/datasources/pet_food_datasource.dart';
import '../../domain/entities/pet_food.dart';
import '../../domain/repositories/pet_food_catalog.dart';

class PetFoodCatalogImpl implements PetFoodCatalog {
  final PetFoodDatasource _petFoodDatasource;

  PetFoodCatalogImpl({required this._petFoodDatasource});

  @override
  Future<PetFood?> findById(String foodId) {
    return _petFoodDatasource.findById(foodId);
  }

  @override
  Future<List<PetFood>> availableFoods() {
    return _petFoodDatasource.availableFoods();
  }

  @override
  Future<List<PetFood>> allFoods() {
    return _petFoodDatasource.allFoods();
  }
}
