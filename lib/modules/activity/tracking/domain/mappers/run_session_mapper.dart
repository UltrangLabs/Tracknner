import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../entities/active_run_session.dart';
import '../entities/run_session.dart';
import '../entities/session_segment.dart';

abstract class RunSessionMapper {
  ActiveRunSession fromDbToActiveSession({
    required Unknown sessionRow,
    required List<Unknown> segmentRows,
  });
  Unknown fromActiveSessionToDb(ActiveRunSession session);
  List<Unknown> fromSegmentsToDb({
    required AppUuid sessionId,
    required List<SessionSegment> segments,
  });
  Unknown fromRunSessionToDb(RunSession session);
}
