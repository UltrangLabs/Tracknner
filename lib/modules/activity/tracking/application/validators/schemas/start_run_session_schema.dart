import 'package:lucid_validation/lucid_validation.dart';

import '../../../domain/dtos/in/start_run_session_dto.dart';

class StartRunSessionValidateSchema extends LucidValidator<StartRunSessionDto> {
  StartRunSessionValidateSchema() {
    ruleFor(
      (dto) => dto.userId.value,
      key: StartRunSessionDto.userIdKey,
    ).validUuid(message: 'Parámetro inválido');
  }
}
