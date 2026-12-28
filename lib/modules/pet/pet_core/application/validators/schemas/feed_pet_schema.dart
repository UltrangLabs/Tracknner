import 'package:lucid_validation/lucid_validation.dart';

import '../../../domain/dtos/in/feed_pet_dto.dart';

class FeedPetValidateSchema extends LucidValidator<FeedPetDto> {
  FeedPetValidateSchema() {
    ruleFor(
      (dto) => dto.userId.value,
      key: FeedPetDto.userIdKey,
    ).validUuid(message: 'Parámetro inválido');

    ruleFor(
      (dto) => dto.foodId,
      key: FeedPetDto.foodIdKey,
    ).notEmpty(message: 'Elige una comida');
  }
}
