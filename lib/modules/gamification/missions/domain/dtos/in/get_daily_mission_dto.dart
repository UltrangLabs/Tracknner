import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class GetDailyMissionDto {
  static const String userIdKey = 'userId';
  static const String petLevelKey = 'petLevel';

  AppUuid get userId;
  int get petLevel;
}
