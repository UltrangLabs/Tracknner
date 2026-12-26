import 'package:lucid_validation/lucid_validation.dart';

import '../../../domain/dtos/in/record_run_pet_dto.dart';

class RecordRunPetValidateSchema extends LucidValidator<RecordRunPetDto> {
  RecordRunPetValidateSchema() {
    ruleFor(
      (dto) => dto.sessionId.value,
      key: RecordRunPetDto.sessionIdKey,
    ).validUuid(message: 'Parámetro inválido');

    ruleFor(
      (dto) => dto.petId.value,
      key: RecordRunPetDto.petIdKey,
    ).validUuid(message: 'Parámetro inválido');
  }
}
