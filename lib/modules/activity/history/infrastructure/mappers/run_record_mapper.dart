import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/errors/error_logger.dart';
import '../../../../../core/domain/errors/user_error_messages.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../domain/entities/run_record.dart';
import '../../domain/mappers/run_record_mapper.dart';

const String _errorPath = 'modules.activity.history.run_record_mapper';

class RunRecordMapperImpl implements RunRecordMapper {
  final ErrorLogger _errorLogger;

  RunRecordMapperImpl({required this._errorLogger});

  @override
  RunRecord fromDbToRunRecord(Unknown row) {
    try {
      return RunRecord(
        id: AppUuid(row['sessionId'] as String),
        startedAt: DateTime.parse(row['startTime'] as String),
        endedAt: DateTime.parse(row['endTime'] as String),
        activeDuration: Duration(seconds: row['totalDurationSeconds'] as int),
        earnedCoins: row['earnedCoins'] as int,
        distanceMeters: (row['totalDistanceMeters'] as num).toDouble(),
        petId: _fromDbToOptionalId(row['petId'] as String?),
      );
    } on Object catch (error, stackTrace) {
      throw _corruptedDataError(error, stackTrace);
    }
  }

  AppUuid? _fromDbToOptionalId(String? id) => id == null ? null : AppUuid(id);

  /// Registra el detalle técnico y devuelve un error con un mensaje seguro.
  CustomError _corruptedDataError(Object error, StackTrace stackTrace) {
    _errorLogger.record(
      error,
      stackTrace,
      source: ErrorSource.database,
      shownMessage: kUserErrorMessages.storage,
    );

    return CustomError.internalServer(
      message: kUserErrorMessages.storage,
      path: _errorPath,
    );
  }
}
