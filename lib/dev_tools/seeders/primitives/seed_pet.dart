import '../../../core/di/injection_container.dart';
import '../../../core/infrastructure/adapters/uuid_adapter.dart';
import '../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../../modules/game_engine/game_engine_module.dart';
import '../../../modules/game_engine/pet_core/infrastructure/mappers/pet_mapper.dart';
import '../../../modules/profile/account/domain/entities/user_entity.dart';
import '../../../modules/profile/account/presentation/constants/profile_constants.dart';

const String _petTable = 'Pet';

/// Usa una mascota del catálogo para que la pantalla cargue su imagen real.
Future<Pet> seedDevPet({
  required User owner,
  required int level,
  required int experience,
}) async {
  final petOption = kAvailablePets.first;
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
