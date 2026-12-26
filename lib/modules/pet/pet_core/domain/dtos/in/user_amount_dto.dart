import '../../../../../../core/domain/types/app_uuid.dart';

abstract interface class UserAmountDto {
  static const String userIdKey = 'userId';
  static const String amountKey = 'amount';

  AppUuid get userId;
  int get amount;
}
