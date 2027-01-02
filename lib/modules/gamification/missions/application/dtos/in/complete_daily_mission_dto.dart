import '../../../../../../core/domain/types/app_uuid.dart';
import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../domain/dtos/in/complete_daily_mission_dto.dart';

typedef ValidatorCompleteDailyMissionDto =
    ValidatorAdapter<CompleteDailyMissionDto>;

class CompleteDailyMissionDtoImpl implements CompleteDailyMissionDto {
  @override
  final AppUuid userId;

  const CompleteDailyMissionDtoImpl._({required this.userId});

  static CompleteDailyMissionDto create({
    required Unknown rawData,
    required ValidatorCompleteDailyMissionDto validator,
  }) {
    final unvalidatedDto = _mapFromRaw(rawData);
    final validatedDto = validator.validate(unvalidatedDto);

    return validatedDto;
  }

  static CompleteDailyMissionDto _mapFromRaw(Unknown rawData) {
    return CompleteDailyMissionDtoImpl._(
      userId: AppUuid(
        rawData[CompleteDailyMissionDto.userIdKey]?.toString() ?? "",
      ),
    );
  }
}
