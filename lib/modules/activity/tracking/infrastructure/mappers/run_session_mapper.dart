import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/errors/error_logger.dart';
import '../../../../../core/domain/errors/user_error_messages.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/entities/run_session.dart';
import '../../domain/entities/session_segment.dart';
import '../../domain/mappers/run_session_mapper.dart';

const String _errorPath = 'modules.activity.tracking.run_session_mapper';

class RunSessionMapperImpl implements RunSessionMapper {
  /// Fila única de `ActiveRunSession`.
  static const int _singletonRow = 1;

  final ErrorLogger _errorLogger;

  RunSessionMapperImpl({required this._errorLogger});

  @override
  ActiveRunSession fromDbToActiveSession({
    required Unknown sessionRow,
    required List<Unknown> segmentRows,
  }) {
    _validateHasSegments(segmentRows);

    return ActiveRunSession(
      id: AppUuid(sessionRow['sessionId'] as String),
      userId: AppUuid(sessionRow['userId'] as String),
      segments: segmentRows.map(_fromDbToSegment).toList(),
    );
  }

  @override
  Unknown fromActiveSessionToDb(ActiveRunSession session) {
    return {
      'singleton': _singletonRow,
      'sessionId': session.id.value,
      'userId': session.userId.value,
    };
  }

  @override
  List<Unknown> fromSegmentsToDb({
    required AppUuid sessionId,
    required List<SessionSegment> segments,
  }) {
    return segments.indexed
        .map(
          (entry) => {
            'sessionId': sessionId.value,
            'position': entry.$1,
            'type': entry.$2.type.name,
            'startedAt': _fromDateToDb(entry.$2.startedAt),
            'endedAt': _fromOptionalDateToDb(entry.$2.endedAt),
          },
        )
        .toList();
  }

  @override
  Unknown fromRunSessionToDb(RunSession session) {
    return {
      'sessionId': session.id.value,
      'userId': session.userId.value,
      'startTime': _fromDateToDb(session.startedAt),
      'endTime': _fromDateToDb(session.endedAt),
      'totalDurationSeconds': session.durationInSeconds,
    };
  }

  SessionSegment _fromDbToSegment(Unknown row) {
    final String? endedAt = row['endedAt'] as String?;

    return SessionSegment(
      type: _fromDbToSegmentType(row['type'] as String),
      startedAt: DateTime.parse(row['startedAt'] as String),
      endedAt: endedAt == null ? null : DateTime.parse(endedAt),
    );
  }

  SegmentType _fromDbToSegmentType(String name) {
    final SegmentType? type = SegmentType.values.asNameMap()[name];

    if (type == null) {
      throw _corruptedDataError('Unknown run session segment type: $name');
    }

    return type;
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

  String _fromDateToDb(DateTime date) => date.toUtc().toIso8601String();

  String? _fromOptionalDateToDb(DateTime? date) {
    return date == null ? null : _fromDateToDb(date);
  }

  void _validateHasSegments(List<Unknown> segmentRows) {
    if (segmentRows.isEmpty) {
      throw _corruptedDataError('Active run session without segments');
    }
  }
}
