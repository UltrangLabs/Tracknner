import '../../../../../core/domain/types/app_uuid.dart';
import '../entities/daily_mission.dart';

abstract class QueryDailyMissionRepository {
  Future<DailyMission?> queryMissionForDate({
    required AppUuid userId,
    required String assignedDate,
  });
}
