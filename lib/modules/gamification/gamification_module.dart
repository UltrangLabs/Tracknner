// 🚪 API Pública del módulo Gamification
import 'missions/di/missions_di.dart';

export 'missions/application/use_cases/get_daily_mission_use_case.dart';
export 'missions/application/use_cases/validate_mission_use_case.dart';
export 'missions/domain/entities/daily_mission.dart';
export 'missions/domain/entities/mission_result.dart';
export 'missions/presentation/widgets/daily_mission_card.dart';

/// Registra en `sl` las features del módulo.
void registerGamificationModule() {
  initMissionsDi();
}
