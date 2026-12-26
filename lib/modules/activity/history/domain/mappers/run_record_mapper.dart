import '../../../../../core/domain/types/unknown_type.dart';
import '../entities/run_record.dart';

abstract class RunRecordMapper {
  RunRecord fromDbToRunRecord(Unknown row);
}
