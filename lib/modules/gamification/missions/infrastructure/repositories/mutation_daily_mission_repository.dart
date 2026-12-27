import '../../../../../core/domain/types/app_uuid.dart';
import '../../domain/datasources/mutation_daily_mission_datasource.dart';
import '../../domain/entities/daily_mission.dart';
import '../../domain/repositories/mutation_daily_mission_repository.dart';

class MutationDailyMissionRepositoryImpl
    implements MutationDailyMissionRepository {
  final MutationDailyMissionDatasource _mutationDatasource;

  MutationDailyMissionRepositoryImpl({required this._mutationDatasource});

  @override
  Future<DailyMission> ensureMissionForDate(DailyMission newMission) {
    return _mutationDatasource.ensureMissionForDate(newMission);
  }

  @override
  Future<DailyMission> completeMissionForDate({
    required AppUuid userId,
    required String assignedDate,
  }) {
    return _mutationDatasource.completeMissionForDate(
      userId: userId,
      assignedDate: assignedDate,
    );
  }
}
