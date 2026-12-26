import '../../../../../core/domain/types/app_uuid.dart';
import '../entities/run_record.dart';

abstract class QueryRunHistoryRepository {
  Future<List<RunRecord>> queryRunHistory();
  Future<RunRecord> queryRunById(AppUuid sessionId);
  Future<RunRecord?> queryLatestRun();
}
