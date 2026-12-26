import '../../../../../../core/domain/types/app_uuid.dart';
import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../domain/dtos/in/get_run_detail_dto.dart';

typedef ValidatorGetRunDetailDto = ValidatorAdapter<GetRunDetailDto>;

class GetRunDetailDtoImpl implements GetRunDetailDto {
  @override
  final AppUuid sessionId;

  const GetRunDetailDtoImpl._({required this.sessionId});

  static GetRunDetailDto create({
    required Unknown rawData,
    required ValidatorGetRunDetailDto validator,
  }) {
    final unvalidatedDto = _mapFromRaw(rawData);
    final validatedDto = validator.validate(unvalidatedDto);

    return validatedDto;
  }

  static GetRunDetailDto _mapFromRaw(Unknown rawData) {
    return GetRunDetailDtoImpl._(
      sessionId: AppUuid(
        rawData[GetRunDetailDto.sessionIdKey]?.toString() ?? "",
      ),
    );
  }
}
