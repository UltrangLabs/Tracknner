import '../../../../../core/domain/types/app_uuid.dart';
import '../dtos/in/create_user_dto.dart';

abstract class MutationUserRepository {
  Future<AppUuid> createUser({required CreateUserDto dto});
}
