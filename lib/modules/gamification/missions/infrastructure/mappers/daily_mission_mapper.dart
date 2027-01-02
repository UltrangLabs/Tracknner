import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/errors/error_logger.dart';
import '../../../../../core/domain/errors/user_error_messages.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../domain/entities/daily_mission.dart';
import '../../domain/entities/daily_mission_status.dart';
import '../../domain/entities/mission_difficulty.dart';
import '../../domain/entities/mission_goal.dart';
import '../../domain/mappers/daily_mission_mapper.dart';

const String _errorPath = 'modules.gamification.missions.daily_mission_mapper';
const String _activeTimeGoalType = 'activeTime';
const int _completedFlag = 1;
const int _pendingFlag = 0;

class DailyMissionMapperImpl implements DailyMissionMapper {
  final ErrorLogger _errorLogger;

  DailyMissionMapperImpl({required this._errorLogger});

  @override
  DailyMission fromDbToDailyMission(Unknown row) {
    return DailyMission(
      id: AppUuid(row['missionId'] as String),
      userId: AppUuid(row['userId'] as String),
      assignedDate: row['assignedDate'] as String,
      difficulty: _fromDbToDifficulty(row['difficulty'] as String),
      goal: _fromDbToGoal(row),
      rewardCoins: row['rewardCoins'] as int,
      status: row['isCompleted'] == _completedFlag
          ? DailyMissionStatus.completed
          : DailyMissionStatus.pending,
    );
  }

  @override
  Unknown fromDailyMissionToDb(DailyMission mission) {
    return {
      'missionId': mission.id.value,
      'userId': mission.userId.value,
      'assignedDate': mission.assignedDate,
      'difficulty': mission.difficulty.name,
      'rewardCoins': mission.rewardCoins,
      'isCompleted': mission.isCompleted ? _completedFlag : _pendingFlag,
      ..._fromGoalToDb(mission.goal),
    };
  }

  Unknown _fromGoalToDb(MissionGoal goal) {
    return switch (goal) {
      ActiveTimeGoal(:final targetDuration) => {
        'goalType': _activeTimeGoalType,
        'targetDurationSeconds': targetDuration.inSeconds,
      },
    };
  }

  MissionGoal _fromDbToGoal(Unknown row) {
    final String goalType = row['goalType'] as String;

    if (goalType != _activeTimeGoalType) {
      throw _corruptedDataError('Unknown daily mission goal type: $goalType');
    }

    return ActiveTimeGoal(
      targetDuration: Duration(seconds: row['targetDurationSeconds'] as int),
    );
  }

  MissionDifficulty _fromDbToDifficulty(String name) {
    final MissionDifficulty? difficulty = MissionDifficulty.values
        .asNameMap()[name];

    if (difficulty == null) {
      throw _corruptedDataError('Unknown daily mission difficulty: $name');
    }

    return difficulty;
  }

  /// Registra el detalle técnico y devuelve un error con un mensaje seguro.
  CustomError _corruptedDataError(String detail) {
    _errorLogger.record(
      StateError(detail),
      StackTrace.current,
      source: ErrorSource.database,
      shownMessage: kUserErrorMessages.storage,
    );

    return CustomError.internalServer(
      message: kUserErrorMessages.storage,
      path: _errorPath,
    );
  }
}
