import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/infrastructure/database/di/database_di.dart';

/// Regla 10 de `.docs/architecture/project-structure.md`: el id de una
/// migración es `<módulo>.<feature>.<nnn>`, con el módulo y la feature donde
/// vive el código que usa la tabla, y una vez publicado no cambia.
final RegExp _idFormat = RegExp(r'^([a-z_]+)\.([a-z_]+)\.(\d{3})$');
final RegExp _declaredId = RegExp(r"String get id => '([^']+)'");
const String _migrationsFolder = 'lib/core/infrastructure/database/migrations';

void main() {
  final List<String> ids = appMigrations()
      .map((migration) => migration.id)
      .toList();

  group('Migration rules', () {
    test('every id follows <module>.<feature>.<nnn>', () {
      final List<String> badIds = ids
          .where((id) => !_idFormat.hasMatch(id))
          .toList();

      expect(badIds, isEmpty);
    });

    test('ids are unique', () {
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('the module and feature of each id exist in lib/modules/', () {
      final List<String> unknown = ids.where((id) {
        final Match? match = _idFormat.firstMatch(id);
        if (match == null) {
          return false;
        }
        final String featureFolder = 'lib/modules/${match[1]}/${match[2]}';
        return !Directory(featureFolder).existsSync();
      }).toList();

      expect(unknown, isEmpty);
    });

    test('each feature numbers its migrations 001, 002… in order', () {
      final Map<String, int> lastNumberByFeature = {};
      final List<String> outOfOrder = [];

      for (final String id in ids) {
        final Match? match = _idFormat.firstMatch(id);
        if (match == null) {
          continue;
        }
        final String feature = '${match[1]}.${match[2]}';
        final int number = int.parse(match[3]!);
        final int expected = (lastNumberByFeature[feature] ?? 0) + 1;

        if (number != expected) {
          outOfOrder.add(id);
        }
        lastNumberByFeature[feature] = number;
      }

      expect(outOfOrder, isEmpty);
    });

    test('each migration file sits in the folder of its module and is '
        'registered', () {
      final List<String> problems = [];

      for (final FileSystemEntity entity in Directory(
        _migrationsFolder,
      ).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('_migration.dart')) {
          continue;
        }
        final Match? declared = _declaredId.firstMatch(
          entity.readAsStringSync(),
        );
        if (declared == null) {
          continue;
        }
        final String id = declared[1]!;
        final String moduleFolder = entity.parent.path.split('/').last;

        if (!id.startsWith('$moduleFolder.')) {
          problems.add('${entity.path}: $id is not in its module folder');
        }
        if (!ids.contains(id)) {
          problems.add('${entity.path}: $id is not in appMigrations()');
        }
      }

      expect(problems, isEmpty);
    });
  });
}
