import 'package:lucid_validation/lucid_validation.dart';

import '../../../domain/dtos/in/close_run_rewards_dto.dart';

class CloseRunRewardsValidateSchema extends LucidValidator<CloseRunRewardsDto> {
  static const int _minActiveDurationSeconds = 0;
  static const int _minPetLevel = 1;

  CloseRunRewardsValidateSchema() {
    ruleFor(
      (dto) => dto.userId.value,
      key: CloseRunRewardsDto.userIdKey,
    ).validUuid(message: 'Parámetro inválido');

    ruleFor(
      (dto) => dto.sessionId.value,
      key: CloseRunRewardsDto.sessionIdKey,
    ).validUuid(message: 'Parámetro inválido');

    ruleFor(
      (dto) => dto.activeDurationSeconds,
      key: CloseRunRewardsDto.activeDurationSecondsKey,
    ).min(
      _minActiveDurationSeconds,
      message: 'La duración activa no puede ser negativa',
    );

    ruleFor(
      (dto) => dto.petLevel,
      key: CloseRunRewardsDto.petLevelKey,
    ).min(_minPetLevel, message: 'El nivel de la mascota es inválido');
  }
}
