import '../../../../../../core/domain/errors/custom_error.dart';
import '../../../../../../core/domain/types/app_uuid.dart';
import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../domain/dtos/in/get_daily_mission_dto.dart';

typedef ValidatorGetDailyMissionDto = ValidatorAdapter<GetDailyMissionDto>;

class GetDailyMissionDtoImpl implements GetDailyMissionDto {
  @override
  final AppUuid userId;
  @override
  final int petLevel;

  const GetDailyMissionDtoImpl._({
    required this.userId,
    required this.petLevel,
  });

  static GetDailyMissionDto create({
    required Unknown rawData,
    required ValidatorGetDailyMissionDto validator,
  }) {
    final unvalidatedDto = _mapFromRaw(rawData);
    final validatedDto = validator.validate(unvalidatedDto);

    return validatedDto;
  }

  static GetDailyMissionDto _mapFromRaw(Unknown rawData) {
    return GetDailyMissionDtoImpl._(
      userId: AppUuid(rawData[GetDailyMissionDto.userIdKey]?.toString() ?? ""),
      petLevel: _parsePetLevel(rawData[GetDailyMissionDto.petLevelKey]),
    );
  }

  static int _parsePetLevel(Object? rawPetLevel) {
    if (rawPetLevel is int) {
      return rawPetLevel;
    }

    throw CustomError.badRequest(
      payload: [
        (
          message: 'El nivel de la mascota es inválido',
          path: GetDailyMissionDto.petLevelKey,
        ),
      ],
      path: 'Validations',
    );
  }
}
