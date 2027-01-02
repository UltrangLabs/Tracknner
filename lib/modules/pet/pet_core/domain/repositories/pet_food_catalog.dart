import '../entities/pet_food.dart';

/// Catálogo de comida de la mascota.
abstract interface class PetFoodCatalog {
  /// La comida [foodId], disponible o no; `null` si no existe.
  Future<PetFood?> findById(String foodId);

  /// Las comidas que se pueden dar hoy, en el orden de la tienda.
  Future<List<PetFood>> availableFoods();

  /// Todo el catálogo, disponible o no, en el orden de la tienda.
  Future<List<PetFood>> allFoods();
}
