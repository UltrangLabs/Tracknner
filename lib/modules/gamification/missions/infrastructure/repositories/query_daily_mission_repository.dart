import '../../../../../core/domain/types/app_uuid.dart';
import '../../domain/datasources/query_daily_mission_datasource.dart';
import '../../domain/entities/daily_mission.dart';
import '../../domain/repositories/query_daily_mission_repository.dart';

class QueryDailyMissionRepositoryImpl implements QueryDailyMissionRepository {
  final QueryDailyMissionDatasource _queryDatasource;

  QueryDailyMissionRepositoryImpl({required this._queryDatasource});

  @override
  Future<DailyMission?> queryMissionForDate({
    required AppUuid userId,
    required String assignedDate,
  }) {
    return _queryDatasource.queryMissionForDate(
      userId: userId,
      assignedDate: assignedDate,
    );
  }
}
