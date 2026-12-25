import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/game_engine/game_engine_module.dart';
import 'package:running/modules/game_engine/pet_core/infrastructure/mappers/pet_mapper.dart';
import 'package:running/modules/profile/account/domain/entities/user_entity.dart';
import 'package:running/modules/profile/account/infrastructure/mappers/user_mapper.dart';

const String _userTable = 'User';
const String _petTable = 'Pet';

Future<List<User>> readUsers() async {
  final rows = await sl<LocalDbClient>().query(_userTable);
  final mapper = UserMapperImpl();

  return rows.map(mapper.fromDbToEntity).toList();
}

Future<User?> readUserById(AppUuid userId) async {
  final rows = await sl<LocalDbClient>().query(
    _userTable,
    conditions: (where: 'userId = ?', whereArgs: [userId.value]),
    limit: 1,
  );

  return rows.isEmpty ? null : UserMapperImpl().fromDbToEntity(rows.first);
}

Future<List<Pet>> readPets() async {
  final rows = await sl<LocalDbClient>().query(_petTable);
  final mapper = PetMapperImpl();

  return rows.map(mapper.fromDbToEntity).toList();
}

Future<Pet?> readPetByUser(AppUuid userId) async {
  final rows = await sl<LocalDbClient>().query(
    _petTable,
    conditions: (where: 'userId = ?', whereArgs: [userId.value]),
    limit: 1,
  );

  return rows.isEmpty ? null : PetMapperImpl().fromDbToEntity(rows.first);
}
