import '../../../../../../core/domain/types/unknown_type.dart';
import '../../../domain/dtos/in/run_session_action_dto.dart';
import 'raw_time_parser.dart';

class RunSessionActionDtoImpl implements RunSessionActionDto {
  @override
  final DateTime tappedAt;

  const RunSessionActionDtoImpl._({required this.tappedAt});

  static RunSessionActionDto create(Unknown rawData) {
    return RunSessionActionDtoImpl._(
      tappedAt: parseRawTime(
        rawData[RunSessionActionDto.tappedAtKey],
        field: RunSessionActionDto.tappedAtKey,
      ),
    );
  }
}
