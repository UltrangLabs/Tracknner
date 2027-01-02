import '../../../../../core/domain/types/unknown_type.dart';
import '../entities/daily_mission.dart';

abstract class DailyMissionMapper {
  DailyMission fromDbToDailyMission(Unknown row);
  Unknown fromDailyMissionToDb(DailyMission mission);
}
