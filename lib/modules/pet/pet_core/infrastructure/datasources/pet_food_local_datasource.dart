import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/pet_food_datasource.dart';
import '../../domain/entities/pet_food.dart';
import '../../domain/mappers/pet_food_mapper.dart';

class PetFoodLocalDatasource implements PetFoodDatasource {
  static const String _tableName = 'PetFood';
  static const int _sqliteTrue = 1;

  final LocalDbClient _dbClient;
  final PetFoodMapper _petFoodMapper;

  PetFoodLocalDatasource({
    required this._dbClient,
    required this._petFoodMapper,
  });

  @override
  Future<PetFood?> findById(String foodId) async {
    final rows = await _dbClient.query(
      _tableName,
      conditions: (where: 'foodId = ?', whereArgs: [foodId]),
      limit: 1,
    );

    return rows.isEmpty ? null : _petFoodMapper.fromDbToEntity(rows.first);
  }

  @override
  Future<List<PetFood>> availableFoods() async {
    final rows = await _dbClient.query(
      _tableName,
      conditions: (where: 'isAvailable = ?', whereArgs: [_sqliteTrue]),
      orderBy: 'sortOrder ASC',
    );

    return rows.map(_petFoodMapper.fromDbToEntity).toList();
  }

  @override
  Future<List<PetFood>> allFoods() async {
    final rows = await _dbClient.query(_tableName, orderBy: 'sortOrder ASC');

    return rows.map(_petFoodMapper.fromDbToEntity).toList();
  }
}
