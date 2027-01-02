import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/query_daily_mission_datasource.dart';
import '../../domain/entities/daily_mission.dart';
import '../../domain/mappers/daily_mission_mapper.dart';
import '../constants/daily_mission_tables.dart';

class QueryDailyMissionLocalDatasource implements QueryDailyMissionDatasource {
  final LocalDbClient _dbClient;
  final DailyMissionMapper _dailyMissionMapper;

  QueryDailyMissionLocalDatasource({
    required this._dbClient,
    required this._dailyMissionMapper,
  });

  @override
  Future<DailyMission?> queryMissionForDate({
    required AppUuid userId,
    required String assignedDate,
  }) async {
    final List<Unknown> rows = await _dbClient.query(
      kDailyMissionTables.dailyMission,
      conditions: (
        where: 'userId = ? AND assignedDate = ?',
        whereArgs: [userId.value, assignedDate],
      ),
      limit: 1,
    );

    return rows.isEmpty
        ? null
        : _dailyMissionMapper.fromDbToDailyMission(rows.single);
  }
}
