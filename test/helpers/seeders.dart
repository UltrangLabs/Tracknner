import 'package:running/core/di/injection_container.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/dev_tools/seeders/primitives/activity/seed_run_session.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/pet/pet_core/infrastructure/mappers/pet_mapper.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/modules/profile/account/domain/entities/user_entity.dart';
import 'package:running/modules/profile/account/infrastructure/mappers/user_mapper.dart';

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

/// Una carrera ya finalizada, con el mismo formato que una real. Con
/// [pausedDuration], corre la mitad, pausa y corre el resto. Con [pet], la
/// acompaña esa mascota.
Future<RunSession> seedRunSession({
  required User owner,
  required DateTime startedAt,
  required Duration activeDuration,
  Duration pausedDuration = Duration.zero,
  int earnedCoins = 0,
  Pet? pet,
}) {
  return seedDevRunSession(
    owner: owner,
    startedAt: startedAt,
    activeDuration: activeDuration,
    pausedDuration: pausedDuration,
    earnedCoins: earnedCoins,
    pet: pet,
  );
}
