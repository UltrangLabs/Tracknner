import 'package:lucid_validation/lucid_validation.dart';

import '../../../domain/dtos/in/complete_daily_mission_dto.dart';

class CompleteDailyMissionValidateSchema
    extends LucidValidator<CompleteDailyMissionDto> {
  CompleteDailyMissionValidateSchema() {
    ruleFor(
      (dto) => dto.userId.value,
      key: CompleteDailyMissionDto.userIdKey,
    ).validUuid(message: 'Parámetro inválido');
  }
}
