import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class GetRunDetailDto {
  static const String sessionIdKey = 'sessionId';

  AppUuid get sessionId;
}
