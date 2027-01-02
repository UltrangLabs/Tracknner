import '../../../../../core/domain/types/unknown_type.dart';
import '../../domain/entities/pet_food.dart';
import '../../domain/mappers/pet_food_mapper.dart';

class PetFoodMapperImpl implements PetFoodMapper {
  static const int _sqliteTrue = 1;

  @override
  PetFood fromDbToEntity(Unknown dbData) {
    return PetFood(
      foodId: dbData['foodId'] as String,
      price: dbData['price'] as int,
      experience: dbData['experience'] as int,
      isAvailable: dbData['isAvailable'] == _sqliteTrue,
      sortOrder: dbData['sortOrder'] as int,
    );
  }
}
