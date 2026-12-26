import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class StartRunSessionDto {
  static const String userIdKey = 'userId';
  static const String startedAtKey = 'startedAt';

  AppUuid get userId;

  DateTime get startedAt;
}
