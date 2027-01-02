import '../../../../../core/domain/database/run_in_transaction.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../core/infrastructure/adapters/uuid_adapter.dart';
import '../../../../profile/profile_module.dart';
import '../../../missions/domain/dtos/in/complete_daily_mission_dto.dart';
import '../../../missions/domain/dtos/in/get_daily_mission_dto.dart';
import '../../../missions/domain/entities/daily_mission.dart';
import '../../../missions/domain/services/local_date_key.dart';
import '../../domain/dtos/in/close_run_rewards_dto.dart';
import '../../domain/entities/daily_reward_totals.dart';
import '../../domain/entities/run_reward.dart';
import '../../domain/entities/run_reward_breakdown.dart';
import '../../domain/repositories/mutation_run_reward_repository.dart';
import '../../domain/repositories/query_run_reward_repository.dart';
import '../../domain/services/run_reward_calculator.dart';
import '../dtos/in/close_run_rewards_dto.dart';

typedef ExecuteCloseRunRewardsUseCase = Future<RunReward> Function(
  Unknown rawData,
);

/// Acciones de `missions` que usa el cierre (se reciben por DI).
typedef DailyMissionAction = Future<DailyMission> Function(Unknown rawData);

/// Premia una carrera terminada: cumple la misión del día si la carrera la
/// logra, guarda la recompensa y acredita las monedas, todo junto o nada.
/// Si la carrera ya tenía recompensa, la devuelve sin pagar otra vez.
class CloseRunRewardsUseCase implements UseCaseStructure<RunReward, Unknown> {
  final QueryRunRewardRepository _queryRepository;
  final MutationRunRewardRepository _mutationRepository;
  final RunRewardCalculator _calculator;
  final DailyMissionAction _getDailyMission;
  final DailyMissionAction _completeDailyMission;
  final ExecuteAddCoinsUseCase _addCoins;
  final RunInTransaction _runInTransaction;
  final ValidatorCloseRunRewardsDto _validator;
  final GetCurrentTime _getCurrentTime;
  final GenerateUuIdV4 _generateUuidV4;

  CloseRunRewardsUseCase({
    required this._queryRepository,
    required this._mutationRepository,
    required this._calculator,
    required this._getDailyMission,
    required this._completeDailyMission,
    required this._addCoins,
    required this._runInTransaction,
    required this._validator,
    required this._getCurrentTime,
    this._generateUuidV4 = generateUuidV4,
  });

  @override
  Future<RunReward> execute(Unknown rawData) async {
    final CloseRunRewardsDto dto = CloseRunRewardsDtoImpl.create(
      rawData: rawData,
      validator: _validator,
    );

    return _runInTransaction(() async {
      final RunReward? savedReward = await _queryRepository
          .queryRewardBySession(dto.sessionId);

      return savedReward ?? _rewardNewRun(dto);
    });
  }

  Future<RunReward> _rewardNewRun(CloseRunRewardsDto dto) async {
    final DateTime rewardedAt = _getCurrentTime();
    final String rewardDate = localDateKeyFor(rewardedAt);

    final DailyMission mission = await _getDailyMission({
      GetDailyMissionDto.userIdKey: dto.userId.value,
      GetDailyMissionDto.petLevelKey: dto.petLevel,
    });
    final DailyRewardTotals rewardedToday = await _queryRepository
        .queryTotalsForDate(userId: dto.userId, rewardDate: rewardDate);

    final RunRewardBreakdown breakdown = _calculator.calculate(
      activeDuration: Duration(seconds: dto.activeDurationSeconds),
      mission: mission,
      rewardedToday: rewardedToday,
    );

    if (breakdown.missionAccomplished) {
      await _completeDailyMission({
        CompleteDailyMissionDto.userIdKey: dto.userId.value,
      });
    }

    final RunReward reward = RunReward(
      id: _generateUuidV4(),
      sessionId: dto.sessionId,
      userId: dto.userId,
      rewardDate: rewardDate,
      rewardedAt: rewardedAt,
      breakdown: breakdown,
    );
    await _mutationRepository.saveReward(reward);

    if (breakdown.grantedCoins > 0) {
      await _addCoins({
        UserAmountDto.userIdKey: dto.userId.value,
        UserAmountDto.amountKey: breakdown.grantedCoins,
      });
    }

    return reward;
  }
}
