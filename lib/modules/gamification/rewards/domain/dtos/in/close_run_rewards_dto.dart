import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class CloseRunRewardsDto {
  static const String userIdKey = 'userId';
  static const String sessionIdKey = 'sessionId';
  static const String activeDurationSecondsKey = 'activeDurationSeconds';
  static const String petLevelKey = 'petLevel';

  AppUuid get userId;
  AppUuid get sessionId;
  int get activeDurationSeconds;
  int get petLevel;
}
