import '../../../../../../core/domain/errors/custom_error.dart';
import '../../../../../../core/domain/types/app_uuid.dart';
import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../domain/dtos/in/close_run_rewards_dto.dart';

typedef ValidatorCloseRunRewardsDto = ValidatorAdapter<CloseRunRewardsDto>;

class CloseRunRewardsDtoImpl implements CloseRunRewardsDto {
  @override
  final AppUuid userId;
  @override
  final AppUuid sessionId;
  @override
  final int activeDurationSeconds;
  @override
  final int petLevel;

  const CloseRunRewardsDtoImpl._({
    required this.userId,
    required this.sessionId,
    required this.activeDurationSeconds,
    required this.petLevel,
  });

  static CloseRunRewardsDto create({
    required Unknown rawData,
    required ValidatorCloseRunRewardsDto validator,
  }) {
    final unvalidatedDto = _mapFromRaw(rawData);
    final validatedDto = validator.validate(unvalidatedDto);

    return validatedDto;
  }

  static CloseRunRewardsDto _mapFromRaw(Unknown rawData) {
    return CloseRunRewardsDtoImpl._(
      userId: AppUuid(rawData[CloseRunRewardsDto.userIdKey]?.toString() ?? ""),
      sessionId: AppUuid(
        rawData[CloseRunRewardsDto.sessionIdKey]?.toString() ?? "",
      ),
      activeDurationSeconds: _parseInteger(
        rawData[CloseRunRewardsDto.activeDurationSecondsKey],
        field: CloseRunRewardsDto.activeDurationSecondsKey,
        message: 'La duración activa es inválida',
      ),
      petLevel: _parseInteger(
        rawData[CloseRunRewardsDto.petLevelKey],
        field: CloseRunRewardsDto.petLevelKey,
        message: 'El nivel de la mascota es inválido',
      ),
    );
  }

  static int _parseInteger(
    Object? rawValue, {
    required String field,
    required String message,
  }) {
    if (rawValue is int) {
      return rawValue;
    }

    throw CustomError.badRequest(
      payload: [(message: message, path: field)],
      path: 'Validations',
    );
  }
}
