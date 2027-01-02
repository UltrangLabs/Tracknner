import '../../../../../core/domain/types/unknown_type.dart';
import '../entities/pet_food.dart';

abstract class PetFoodMapper {
  PetFood fromDbToEntity(Unknown dbData);
}
