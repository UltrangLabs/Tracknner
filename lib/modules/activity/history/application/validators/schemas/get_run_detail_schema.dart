import 'package:lucid_validation/lucid_validation.dart';

import '../../../domain/dtos/in/get_run_detail_dto.dart';

class GetRunDetailValidateSchema extends LucidValidator<GetRunDetailDto> {
  GetRunDetailValidateSchema() {
    ruleFor(
      (dto) => dto.sessionId.value,
      key: GetRunDetailDto.sessionIdKey,
    ).validUuid(message: 'Parámetro inválido');
  }
}
