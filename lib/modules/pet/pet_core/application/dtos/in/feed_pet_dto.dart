import '../../../../../../core/domain/types/app_uuid.dart';
import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../domain/dtos/in/feed_pet_dto.dart';

typedef ValidatorFeedPetDto = ValidatorAdapter<FeedPetDto>;

class FeedPetDtoImpl implements FeedPetDto {
  @override
  final AppUuid userId;
  @override
  final String foodId;

  const FeedPetDtoImpl._({required this.userId, required this.foodId});

  static FeedPetDto create({
    required Unknown rawData,
    required ValidatorFeedPetDto validator,
  }) {
    return validator.validate(_mapFromRaw(rawData));
  }

  static FeedPetDto _mapFromRaw(Unknown rawData) {
    return FeedPetDtoImpl._(
      userId: AppUuid(rawData[FeedPetDto.userIdKey]?.toString() ?? ''),
      foodId: rawData[FeedPetDto.foodIdKey]?.toString().trim() ?? '',
    );
  }
}
