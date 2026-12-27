import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/errors/user_error_messages.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/mutation_daily_mission_datasource.dart';
import '../../domain/entities/daily_mission.dart';
import '../../domain/mappers/daily_mission_mapper.dart';
import '../constants/daily_mission_tables.dart';

const String _isCompletedColumn = 'isCompleted';
const int _completedFlag = 1;
const String _missionOfDayCondition = 'userId = ? AND assignedDate = ?';

const String _errorPath =
    'modules.gamification.missions.mutation_daily_mission_local_datasource';

class MutationDailyMissionLocalDatasource
    implements MutationDailyMissionDatasource {
  final LocalDbClient _dbClient;
  final DailyMissionMapper _dailyMissionMapper;

  MutationDailyMissionLocalDatasource({
    required this._dbClient,
    required this._dailyMissionMapper,
  });

  @override
  Future<DailyMission> ensureMissionForDate(DailyMission newMission) {
    return _dbClient.transaction((txn) async {
      await _validateUserExists(txn, newMission.userId);
      await _insertIfDayIsFree(txn, newMission);

      final Unknown? row = await _findMissionRow(
        txn,
        userId: newMission.userId,
        assignedDate: newMission.assignedDate,
      );

      if (row == null) {
        throw CustomError.internalServer(
          message: kUserErrorMessages.storage,
          path: _errorPath,
        );
      }

      return _dailyMissionMapper.fromDbToDailyMission(row);
    });
  }

  @override
  Future<DailyMission> completeMissionForDate({
    required AppUuid userId,
    required String assignedDate,
  }) {
    return _dbClient.transaction((txn) async {
      final Unknown? row = await _findMissionRow(
        txn,
        userId: userId,
        assignedDate: assignedDate,
      );

      if (row == null) {
        throw CustomError.notFound(
          message: 'No encontramos la misión de hoy',
          path: _errorPath,
        );
      }

      if (row[_isCompletedColumn] == _completedFlag) {
        throw CustomError.conflict(
          message: 'La misión de hoy ya está cumplida',
          path: _errorPath,
        );
      }

      await txn.update(
        kDailyMissionTables.dailyMission,
        {_isCompletedColumn: _completedFlag},
        conditions: (
          where: _missionOfDayCondition,
          whereArgs: [userId.value, assignedDate],
        ),
      );

      return _dailyMissionMapper.fromDbToDailyMission({
        ...row,
        _isCompletedColumn: _completedFlag,
      });
    });
  }

  /// `INSERT OR IGNORE`: el índice único (usuario, día) descarta la fila si ya
  /// hay una misión ese día, aunque dos llamadas lleguen a la vez.
  Future<void> _insertIfDayIsFree(LocalDbClient txn, DailyMission mission) {
    final Unknown values = _dailyMissionMapper.fromDailyMissionToDb(mission);
    final String columns = values.keys.join(', ');
    final String placeholders = List.filled(values.length, '?').join(', ');

    return txn.rawInsert(
      'INSERT OR IGNORE INTO ${kDailyMissionTables.dailyMission} '
      '($columns) VALUES ($placeholders)',
      values.values.toList(),
    );
  }

  Future<Unknown?> _findMissionRow(
    LocalDbClient txn, {
    required AppUuid userId,
    required String assignedDate,
  }) async {
    final List<Unknown> rows = await txn.query(
      kDailyMissionTables.dailyMission,
      conditions: (
        where: _missionOfDayCondition,
        whereArgs: [userId.value, assignedDate],
      ),
      limit: 1,
    );

    return rows.isEmpty ? null : rows.single;
  }

  Future<void> _validateUserExists(LocalDbClient txn, AppUuid userId) async {
    final List<Unknown> rows = await txn.query(
      kDailyMissionTables.user,
      columns: ['userId'],
      conditions: (where: 'userId = ?', whereArgs: [userId.value]),
      limit: 1,
    );

    if (rows.isEmpty) {
      throw CustomError.notFound(
        message: 'No encontramos tu cuenta',
        path: _errorPath,
      );
    }
  }
}
