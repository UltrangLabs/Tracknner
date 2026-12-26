import '../../../../../core/domain/types/app_uuid.dart';
import '../entities/run_record.dart';

abstract class QueryRunHistoryDatasource {
  Future<List<RunRecord>> queryRunHistory();
  Future<RunRecord> queryRunById(AppUuid sessionId);
  Future<RunRecord?> queryLatestRun();
}
