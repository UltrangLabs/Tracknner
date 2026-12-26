import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class EnsureUserPetDto {
  static const String userIdKey = 'userId';
  static const String nameKey = 'name';
  static const String breedKey = 'breed';
  static const String imageAssetNameKey = 'imageAssetName';

  AppUuid get userId;
  String get name;
  String get breed;
  String get imageAssetName;
}
