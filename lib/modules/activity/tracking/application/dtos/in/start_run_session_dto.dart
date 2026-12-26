import '../../../../../../core/domain/types/app_uuid.dart';
import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../domain/dtos/in/start_run_session_dto.dart';
import 'raw_time_parser.dart';

typedef ValidatorStartRunSessionDto = ValidatorAdapter<StartRunSessionDto>;

class StartRunSessionDtoImpl implements StartRunSessionDto {
  @override
  final AppUuid userId;
  @override
  final DateTime startedAt;

  const StartRunSessionDtoImpl._({
    required this.userId,
    required this.startedAt,
  });

  static StartRunSessionDto create({
    required Unknown rawData,
    required ValidatorStartRunSessionDto validator,
  }) {
    final unvalidatedDto = _mapFromRaw(rawData);
    final validatedDto = validator.validate(unvalidatedDto);

    return validatedDto;
  }

  static StartRunSessionDto _mapFromRaw(Unknown rawData) {
    return StartRunSessionDtoImpl._(
      userId: AppUuid(rawData[StartRunSessionDto.userIdKey]?.toString() ?? ""),
      startedAt: parseRawTime(
        rawData[StartRunSessionDto.startedAtKey],
        field: StartRunSessionDto.startedAtKey,
      ),
    );
  }
}
