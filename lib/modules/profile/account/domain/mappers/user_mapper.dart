import '../../../../../core/domain/types/unknown_type.dart';
import '../dtos/in/create_user_dto.dart';
import '../entities/user_entity.dart';

abstract class UserMapper {
  User fromDbToEntity(Unknown dbData);
  Unknown fromEntityToDb(User user);
  Unknown fromCreateDtoToDb(CreateUserDto dto);
}
