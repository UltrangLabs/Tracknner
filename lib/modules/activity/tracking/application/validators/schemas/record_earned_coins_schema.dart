import 'package:lucid_validation/lucid_validation.dart';

import '../../../domain/dtos/in/record_earned_coins_dto.dart';

class RecordEarnedCoinsValidateSchema
    extends LucidValidator<RecordEarnedCoinsDto> {
  static const int _minCoins = 0;

  RecordEarnedCoinsValidateSchema() {
    ruleFor(
      (dto) => dto.sessionId.value,
      key: RecordEarnedCoinsDto.sessionIdKey,
    ).validUuid(message: 'Parámetro inválido');

    ruleFor(
      (dto) => dto.earnedCoins,
      key: RecordEarnedCoinsDto.earnedCoinsKey,
    ).min(_minCoins, message: 'Las monedas no pueden ser negativas');
  }
}
