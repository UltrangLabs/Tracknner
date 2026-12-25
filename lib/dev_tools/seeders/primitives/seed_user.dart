import '../../../core/di/injection_container.dart';
import '../../../core/infrastructure/adapters/uuid_adapter.dart';
import '../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../../modules/profile/account/domain/entities/user_entity.dart';
import '../../../modules/profile/account/infrastructure/mappers/user_mapper.dart';

const String _userTable = 'User';

Future<User> seedDevUser({
  String name = 'Runner Dev',
  required int virtualCoins,
}) async {
  final user = User(
    id: generateUuidV4(),
    name: name,
    virtualCoins: virtualCoins,
    currentStreak: 0,
    highestStreak: 0,
    isPremium: false,
  );

  await sl<LocalDbClient>().insert(
    _userTable,
    UserMapperImpl().fromEntityToDb(user),
  );

  return user;
}
