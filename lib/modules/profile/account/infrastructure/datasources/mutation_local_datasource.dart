import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/mutation_user_datarource.dart';
import '../../domain/dtos/in/create_user_dto.dart';
import '../../domain/mappers/user_mapper.dart';

class MutationUserLocalDatasource implements MutationUserDatarource {
  final LocalDbClient _dbClient;
  final UserMapper _mapperUser;
  final String _userTableName = 'User';
  final String _userIdColumn = 'userId';

  MutationUserLocalDatasource({
    required this._dbClient,
    required this._mapperUser,
  });

  @override
  Future<AppUuid> createUser({required CreateUserDto dto}) async {
    await _validateUserExist(dto);

    final DbValues valuesToInsert = _mapperUser.fromCreateDtoToDb(dto);
    final int insertedId = await _dbClient.insert(
      _userTableName,
      valuesToInsert,
    );

    if (insertedId == 0) {
      throw CustomError.internalServer(message: "Error al crear el usuario");
    }

    return AppUuid(valuesToInsert[_userIdColumn] as String);
  }

  Future<void> _validateUserExist(CreateUserDto dto) async {
    final queryExisting = await _dbClient.query(
      _userTableName,
      conditions: (where: 'name = ?', whereArgs: [dto.name]),
    );

    if (queryExisting.isNotEmpty) {
      throw CustomError.badRequest(
        payload: [
          (message: "There is an user with that name", path: "create user"),
        ],
        path: "MutationUserLocalDatasource",
      );
    }
  }
}
