import 'package:running/core/di/injection_container.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/game_engine/game_engine_module.dart';
import 'package:running/modules/game_engine/pet_core/infrastructure/mappers/pet_mapper.dart';
import 'package:running/modules/profile/account/domain/entities/user_entity.dart';
import 'package:running/modules/profile/account/infrastructure/mappers/user_mapper.dart';
import 'package:running/modules/profile/account/presentation/constants/profile_constants.dart';

const String _userTable = 'User';
const String _petTable = 'Pet';

Future<User> seedUser({
  String name = 'Runner Seed',
  int virtualCoins = 30,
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

Future<Pet> seedPet({
  required User owner,
  int level = 1,
  int experience = 0,
}) async {
  // Mascota real del catálogo: integration_test carga su imagen en pantalla.
  final petOption = kAvailablePets.last;
  final pet = Pet(
    id: generateUuidV4(),
    userId: owner.id,
    name: petOption.name,
    breed: petOption.breed,
    imageAssetName: petOption.imagePath,
    level: level,
    experience: experience,
  );

  await sl<LocalDbClient>().insert(
    _petTable,
    PetMapperImpl().fromEntityToDb(pet),
  );

  return pet;
}
