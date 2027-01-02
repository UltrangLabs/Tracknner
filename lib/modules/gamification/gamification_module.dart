// 🚪 API Pública del módulo Gamification
import 'missions/di/missions_di.dart';
import 'rewards/di/rewards_di.dart';

export 'missions/application/use_cases/complete_daily_mission_use_case.dart';
export 'missions/application/use_cases/get_daily_mission_use_case.dart';
export 'missions/di/missions_di.dart'
    show completeDailyMissionActionName, getDailyMissionActionName;
export 'missions/domain/dtos/in/complete_daily_mission_dto.dart';
export 'missions/domain/dtos/in/get_daily_mission_dto.dart';
export 'missions/domain/entities/daily_mission.dart';
export 'missions/domain/entities/daily_mission_status.dart';
export 'missions/domain/entities/mission_attempt.dart';
export 'missions/domain/entities/mission_difficulty.dart';
export 'missions/domain/entities/mission_goal.dart';
export 'missions/presentation/widgets/daily_mission_card.dart';
export 'rewards/application/use_cases/close_run_rewards_use_case.dart'
    show CloseRunRewardsUseCase, ExecuteCloseRunRewardsUseCase;
export 'rewards/domain/constants/reward_rules.dart';
export 'rewards/domain/dtos/in/close_run_rewards_dto.dart';
export 'rewards/domain/entities/run_reward.dart';
export 'rewards/domain/entities/run_reward_breakdown.dart';
export 'rewards/presentation/constants/rewards_keys.dart';
export 'rewards/presentation/screens/run_summary_screen.dart';

/// Registra en `sl` las features del módulo.
void registerGamificationModule() {
  initMissionsDi();
  initRewardsDi();
}
