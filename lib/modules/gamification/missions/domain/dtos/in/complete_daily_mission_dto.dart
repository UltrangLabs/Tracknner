import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class CompleteDailyMissionDto {
  static const String userIdKey = 'userId';

  AppUuid get userId;
}
