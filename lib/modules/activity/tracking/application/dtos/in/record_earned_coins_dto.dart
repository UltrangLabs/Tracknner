import '../../../../../../core/domain/errors/custom_error.dart';
import '../../../../../../core/domain/types/app_uuid.dart';
import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../domain/dtos/in/record_earned_coins_dto.dart';

typedef ValidatorRecordEarnedCoinsDto = ValidatorAdapter<RecordEarnedCoinsDto>;

class RecordEarnedCoinsDtoImpl implements RecordEarnedCoinsDto {
  @override
  final AppUuid sessionId;
  @override
  final int earnedCoins;

  const RecordEarnedCoinsDtoImpl._({
    required this.sessionId,
    required this.earnedCoins,
  });

  static RecordEarnedCoinsDto create({
    required Unknown rawData,
    required ValidatorRecordEarnedCoinsDto validator,
  }) {
    final unvalidatedDto = _mapFromRaw(rawData);
    final validatedDto = validator.validate(unvalidatedDto);

    return validatedDto;
  }

  static RecordEarnedCoinsDto _mapFromRaw(Unknown rawData) {
    return RecordEarnedCoinsDtoImpl._(
      sessionId: AppUuid(
        rawData[RecordEarnedCoinsDto.sessionIdKey]?.toString() ?? "",
      ),
      earnedCoins: _parseCoins(rawData[RecordEarnedCoinsDto.earnedCoinsKey]),
    );
  }

  static int _parseCoins(Object? rawCoins) {
    if (rawCoins is int) {
      return rawCoins;
    }

    throw CustomError.badRequest(
      payload: [
        (
          message: 'Las monedas son inválidas',
          path: RecordEarnedCoinsDto.earnedCoinsKey,
        ),
      ],
      path: 'Validations',
    );
  }
}
