import '../../../../../../core/domain/types/app_uuid.dart';

/// Darle a la mascota del usuario [userId] la comida [foodId] del catálogo.
abstract interface class FeedPetDto {
  static const String userIdKey = 'userId';
  static const String foodIdKey = 'foodId';

  AppUuid get userId;
  String get foodId;
}
