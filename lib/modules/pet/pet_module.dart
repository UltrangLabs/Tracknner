// 🚪 API Pública del módulo Pet
import 'pet_core/di/pet_core_di.dart';

export 'pet_core/application/use_cases/add_experience_use_case.dart';
export 'pet_core/application/use_cases/ensure_user_pet_use_case.dart';
export 'pet_core/application/use_cases/feed_pet_use_case.dart';
export 'pet_core/application/use_cases/get_available_foods_use_case.dart';
export 'pet_core/application/use_cases/get_pet_food_catalog_use_case.dart';
export 'pet_core/di/pet_core_di.dart'
    show feedPetActionName, petFoodCatalogActionName;
export 'pet_core/domain/dtos/in/ensure_user_pet_dto.dart' show EnsureUserPetDto;
export 'pet_core/domain/dtos/in/feed_pet_dto.dart';
export 'pet_core/domain/entities/pet.dart';
export 'pet_core/domain/entities/pet_food.dart';
export 'pet_core/domain/entities/pet_progress.dart';
export 'pet_core/domain/services/progression_rules.dart';
export 'pet_core/presentation/constants/pet_keys.dart';
export 'pet_core/presentation/constants/pet_options.dart';
export 'pet_core/presentation/screens/pet_screen.dart';
export 'pet_core/presentation/widgets/pet_avatar.dart';
export 'pet_core/presentation/widgets/pet_carousel_banner.dart';
export 'pet_core/presentation/widgets/pet_progress_section.dart';

/// Registra en `sl` las features del módulo.
void registerPetModule() {
  initPetCoreDi();
}
