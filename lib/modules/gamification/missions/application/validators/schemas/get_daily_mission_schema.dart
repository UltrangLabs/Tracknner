import 'package:lucid_validation/lucid_validation.dart';

import '../../../domain/dtos/in/get_daily_mission_dto.dart';

class GetDailyMissionValidateSchema extends LucidValidator<GetDailyMissionDto> {
  static const int _minPetLevel = 1;

  GetDailyMissionValidateSchema() {
    ruleFor(
      (dto) => dto.userId.value,
      key: GetDailyMissionDto.userIdKey,
    ).validUuid(message: 'Parámetro inválido');

    ruleFor(
      (dto) => dto.petLevel,
      key: GetDailyMissionDto.petLevelKey,
    ).min(_minPetLevel, message: 'El nivel de la mascota es inválido');
  }
}
