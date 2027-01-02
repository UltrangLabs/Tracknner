import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class RecordEarnedCoinsDto {
  static const String sessionIdKey = 'sessionId';
  static const String earnedCoinsKey = 'earnedCoins';

  AppUuid get sessionId;
  int get earnedCoins;
}
