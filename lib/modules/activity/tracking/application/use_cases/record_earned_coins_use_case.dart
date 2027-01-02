import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../domain/dtos/in/record_earned_coins_dto.dart';
import '../../domain/repositories/mutation_run_session_repository.dart';
import '../dtos/in/record_earned_coins_dto.dart';

typedef ExecuteRecordEarnedCoinsUseCase = Future<void> Function(
  Unknown rawData,
);

/// Anota en una carrera ya guardada las monedas que ganó. Reemplaza el valor
/// en lugar de sumarlo, así un reintento no duplica las monedas.
class RecordEarnedCoinsUseCase implements UseCaseStructure<void, Unknown> {
  final MutationRunSessionRepository _mutationRepository;
  final ValidatorRecordEarnedCoinsDto _validator;

  RecordEarnedCoinsUseCase({
    required this._mutationRepository,
    required this._validator,
  });

  @override
  Future<void> execute(Unknown rawData) async {
    final RecordEarnedCoinsDto dto = RecordEarnedCoinsDtoImpl.create(
      rawData: rawData,
      validator: _validator,
    );

    await _mutationRepository.recordEarnedCoins(
      sessionId: dto.sessionId,
      earnedCoins: dto.earnedCoins,
    );
  }
}
