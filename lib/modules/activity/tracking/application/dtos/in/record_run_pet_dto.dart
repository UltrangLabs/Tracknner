import '../../../../../../core/domain/types/app_uuid.dart';
import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../domain/dtos/in/record_run_pet_dto.dart';

typedef ValidatorRecordRunPetDto = ValidatorAdapter<RecordRunPetDto>;

class RecordRunPetDtoImpl implements RecordRunPetDto {
  @override
  final AppUuid sessionId;
  @override
  final AppUuid petId;

  const RecordRunPetDtoImpl._({required this.sessionId, required this.petId});

  static RecordRunPetDto create({
    required Unknown rawData,
    required ValidatorRecordRunPetDto validator,
  }) {
    final unvalidatedDto = _mapFromRaw(rawData);
    final validatedDto = validator.validate(unvalidatedDto);

    return validatedDto;
  }

  static RecordRunPetDto _mapFromRaw(Unknown rawData) {
    return RecordRunPetDtoImpl._(
      sessionId: AppUuid(
        rawData[RecordRunPetDto.sessionIdKey]?.toString() ?? "",
      ),
      petId: AppUuid(rawData[RecordRunPetDto.petIdKey]?.toString() ?? ""),
    );
  }
}
