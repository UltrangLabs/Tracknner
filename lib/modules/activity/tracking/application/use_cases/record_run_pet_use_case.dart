import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../domain/dtos/in/record_run_pet_dto.dart';
import '../../domain/repositories/mutation_run_session_repository.dart';
import '../dtos/in/record_run_pet_dto.dart';

typedef ExecuteRecordRunPetUseCase = Future<void> Function(Unknown rawData);

/// Anota en una carrera ya guardada la mascota que la acompañó. Reemplaza el
/// valor, así un reintento deja la misma mascota.
class RecordRunPetUseCase implements UseCaseStructure<void, Unknown> {
  final MutationRunSessionRepository _mutationRepository;
  final ValidatorRecordRunPetDto _validator;

  RecordRunPetUseCase({
    required this._mutationRepository,
    required this._validator,
  });

  @override
  Future<void> execute(Unknown rawData) async {
    final RecordRunPetDto dto = RecordRunPetDtoImpl.create(
      rawData: rawData,
      validator: _validator,
    );

    await _mutationRepository.recordRunPet(
      sessionId: dto.sessionId,
      petId: dto.petId,
    );
  }
}
