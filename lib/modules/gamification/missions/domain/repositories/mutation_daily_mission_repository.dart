import '../../../../../core/domain/types/app_uuid.dart';
import '../entities/daily_mission.dart';

abstract class MutationDailyMissionRepository {
  /// Guarda [newMission] si su usuario aún no tiene misión ese día, y devuelve
  /// la misión guardada de ese día.
  Future<DailyMission> ensureMissionForDate(DailyMission newMission);

  Future<DailyMission> completeMissionForDate({
    required AppUuid userId,
    required String assignedDate,
  });
}
