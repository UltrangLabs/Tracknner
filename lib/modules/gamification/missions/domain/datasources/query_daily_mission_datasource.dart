import '../../../../../core/domain/types/app_uuid.dart';
import '../entities/daily_mission.dart';

abstract class QueryDailyMissionDatasource {
  Future<DailyMission?> queryMissionForDate({
    required AppUuid userId,
    required String assignedDate,
  });
}
