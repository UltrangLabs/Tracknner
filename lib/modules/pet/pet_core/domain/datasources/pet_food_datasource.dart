import '../entities/pet_food.dart';

abstract class PetFoodDatasource {
  Future<PetFood?> findById(String foodId);
  Future<List<PetFood>> availableFoods();
  Future<List<PetFood>> allFoods();
}
