import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class RecordRunPetDto {
  static const String sessionIdKey = 'sessionId';
  static const String petIdKey = 'petId';

  AppUuid get sessionId;
  AppUuid get petId;
}
