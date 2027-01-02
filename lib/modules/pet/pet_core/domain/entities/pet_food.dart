/// Una comida del catálogo. Su nombre se resuelve en presentación con
/// [foodId], para poder traducirlo.
class PetFood {
  final String foodId;
  final int price;
  final int experience;
  final bool isAvailable;
  final int sortOrder;

  const PetFood({
    required this.foodId,
    required this.price,
    required this.experience,
    required this.isAvailable,
    required this.sortOrder,
  });
}
