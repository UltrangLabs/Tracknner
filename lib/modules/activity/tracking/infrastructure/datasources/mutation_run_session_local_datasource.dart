import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/mutation_run_session_datasource.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/entities/run_session.dart';
import '../../domain/entities/session_segment.dart';
import '../../domain/mappers/run_session_mapper.dart';
import '../constants/run_session_tables.dart';

const String _earnedCoinsColumn = 'earnedCoins';
const String _petIdColumn = 'petId';
const String _isAccompaniedByPetColumn = 'isAccompaniedByPet';
const String _userIdColumn = 'userId';

const String _errorPath =
    'modules.activity.tracking.mutation_run_session_local_datasource';

class MutationRunSessionLocalDatasource
    implements MutationRunSessionDatasource {
  final LocalDbClient _dbClient;
  final RunSessionMapper _runSessionMapper;

  MutationRunSessionLocalDatasource({
    required this._dbClient,
    required this._runSessionMapper,
  });

  @override
  Future<void> createActiveSession(ActiveRunSession session) {
    return _dbClient.transaction((txn) async {
      await _validateNoActiveSession(txn);
      await txn.insert(
        kRunSessionTables.activeSession,
        _runSessionMapper.fromActiveSessionToDb(session),
      );
      await _saveSegments(
        txn: txn,
        sessionId: session.id,
        segments: session.segments,
      );
    });
  }

  @override
  Future<void> saveActiveSession(ActiveRunSession session) {
    return _dbClient.transaction((txn) async {
      await _validateIsActiveSession(txn: txn, sessionId: session.id);
      await _saveSegments(
        txn: txn,
        sessionId: session.id,
        segments: session.segments,
      );
    });
  }

  /// Guarda la carrera finalizada con sus tramos cerrados y borra la carrera
  /// en curso, todo en una sola transacción.
  @override
  Future<void> finishSession(RunSession session) {
    return _dbClient.transaction((txn) async {
      await _validateIsActiveSession(txn: txn, sessionId: session.id);
      await txn.insert(
        kRunSessionTables.runningSession,
        _runSessionMapper.fromRunSessionToDb(session),
      );
      await _saveSegments(
        txn: txn,
        sessionId: session.id,
        segments: session.segments,
      );
      await txn.delete(
        kRunSessionTables.activeSession,
        conditions: (where: 'sessionId = ?', whereArgs: [session.id.value]),
      );
    });
  }

  @override
  Future<void> recordEarnedCoins({
    required AppUuid sessionId,
    required int earnedCoins,
  }) async {
    final int updatedRows = await _dbClient.update(
      kRunSessionTables.runningSession,
      {_earnedCoinsColumn: earnedCoins},
      conditions: (where: 'sessionId = ?', whereArgs: [sessionId.value]),
    );

    if (updatedRows == 0) {
      throw CustomError.notFound(
        message: 'No encontramos esa carrera',
        path: _errorPath,
      );
    }
  }

  /// Solo acepta la mascota del dueño de la carrera.
  @override
  Future<void> recordRunPet({
    required AppUuid sessionId,
    required AppUuid petId,
  }) {
    return _dbClient.transaction((txn) async {
      final String ownerId = await _findRunOwner(txn, sessionId);
      await _validatePetOfOwner(txn: txn, petId: petId, ownerId: ownerId);

      await txn.update(
        kRunSessionTables.runningSession,
        {_petIdColumn: petId.value, _isAccompaniedByPetColumn: 1},
        conditions: (where: 'sessionId = ?', whereArgs: [sessionId.value]),
      );
    });
  }

  Future<String> _findRunOwner(LocalDbClient txn, AppUuid sessionId) async {
    final rows = await txn.query(
      kRunSessionTables.runningSession,
      columns: [_userIdColumn],
      conditions: (where: 'sessionId = ?', whereArgs: [sessionId.value]),
      limit: 1,
    );

    if (rows.isEmpty) {
      throw CustomError.notFound(
        message: 'No encontramos esa carrera',
        path: _errorPath,
      );
    }

    return rows.single[_userIdColumn].toString();
  }

  Future<void> _validatePetOfOwner({
    required LocalDbClient txn,
    required AppUuid petId,
    required String ownerId,
  }) async {
    final rows = await txn.query(
      kRunSessionTables.pet,
      columns: [_petIdColumn],
      conditions: (
        where: 'petId = ? AND userId = ?',
        whereArgs: [petId.value, ownerId],
      ),
      limit: 1,
    );

    if (rows.isEmpty) {
      throw CustomError.notFound(
        message: 'No encontramos esa mascota',
        path: _errorPath,
      );
    }
  }

  /// Inserta o reemplaza cada tramo por su posición.
  Future<void> _saveSegments({
    required LocalDbClient txn,
    required AppUuid sessionId,
    required List<SessionSegment> segments,
  }) async {
    final rows = _runSessionMapper.fromSegmentsToDb(
      sessionId: sessionId,
      segments: segments,
    );

    for (final row in rows) {
      await txn.insert(kRunSessionTables.segment, row);
    }
  }

  Future<void> _validateNoActiveSession(LocalDbClient txn) async {
    final rows = await txn.query(kRunSessionTables.activeSession, limit: 1);

    if (rows.isNotEmpty) {
      throw CustomError.conflict(
        message: 'Ya hay una carrera en curso',
        path: _errorPath,
      );
    }
  }

  Future<void> _validateIsActiveSession({
    required LocalDbClient txn,
    required AppUuid sessionId,
  }) async {
    final rows = await txn.query(
      kRunSessionTables.activeSession,
      conditions: (where: 'sessionId = ?', whereArgs: [sessionId.value]),
      limit: 1,
    );

    if (rows.isEmpty) {
      throw CustomError.notFound(
        message: 'No hay una carrera en curso',
        path: _errorPath,
      );
    }
  }
}
