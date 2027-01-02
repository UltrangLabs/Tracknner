import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'dependency_rules.dart';

void main() {
  group('Dependency rules on lib/', () {
    final ImportGraph graph = readImportGraph(Directory('lib'));

    test('reads the project files', () {
      expect(graph.keys, contains('lib/main.dart'));
      expect(graph.keys, contains('lib/app/di/app_di.dart'));
    });

    test('core/ and shared/ import neither app/ nor modules/', () {
      expect(coreAndSharedViolations(graph), isEmpty);
    });

    test('profile imports no other module nor app/', () {
      expect(sharedModuleViolations(graph), isEmpty);
    });

    test('a business module imports no other business module nor app/', () {
      expect(crossModuleViolations(graph), isEmpty);
    });

    test('other modules and app/ only import a module through its api', () {
      expect(internalFileViolations(graph), isEmpty);
    });

    test('features of a module have no import cycles', () {
      expect(featureCycleViolations(graph), isEmpty);
    });

    test('only main.dart and dev_tools/ import dev_tools/', () {
      expect(devToolsViolations(graph), isEmpty);
    });

    test('isolated packages are only imported by their adapter', () {
      expect(
        isolatedPackageViolations(readPackageImports(Directory('lib'))),
        isEmpty,
      );
    });
  });

  // Comprueba que cada regla detecta su violación, para que el grupo anterior
  // no pase en silencio si el verificador tuviera un fallo.
  group('Dependency rules detect violations', () {
    test('rule 1 flags core/ importing a module', () {
      final ImportGraph graph = {
        'lib/core/a.dart': {'lib/modules/pet/pet_module.dart'},
        'lib/shared/b.dart': {'lib/app/di/app_di.dart'},
      };

      expect(coreAndSharedViolations(graph), hasLength(2));
    });

    test('rule 2 flags profile importing a business module', () {
      final ImportGraph graph = {
        'lib/modules/profile/account/a.dart': {
          'lib/modules/pet/pet_module.dart',
        },
      };

      expect(sharedModuleViolations(graph), hasLength(1));
    });

    test('rule 3 flags a business module importing another one', () {
      final ImportGraph graph = {
        'lib/modules/pet/pet_core/a.dart': {
          'lib/modules/gamification/gamification_module.dart',
          'lib/modules/profile/profile_module.dart',
        },
      };

      expect(crossModuleViolations(graph), [
        'lib/modules/pet/pet_core/a.dart → '
            'lib/modules/gamification/gamification_module.dart',
      ]);
    });

    test('rule 4 flags an internal file and allows dev_tools/', () {
      final ImportGraph graph = {
        'lib/app/home/a.dart': {'lib/modules/pet/pet_core/b.dart'},
        'lib/dev_tools/seeders/c.dart': {'lib/modules/pet/pet_core/b.dart'},
      };

      expect(internalFileViolations(graph), [
        'lib/app/home/a.dart → lib/modules/pet/pet_core/b.dart',
      ]);
    });

    test('rule 5 flags a cycle between features of a module', () {
      final ImportGraph graph = {
        'lib/modules/pet/store/a.dart': {'lib/modules/pet/inventory/b.dart'},
        'lib/modules/pet/inventory/b.dart': {'lib/modules/pet/store/a.dart'},
      };

      expect(featureCycleViolations(graph), [
        'pet/inventory → pet/store → pet/inventory',
      ]);
    });

    test('rule 6 flags dev_tools/ imported outside main.dart', () {
      final ImportGraph graph = {
        'lib/main.dart': {'lib/dev_tools/seeders/dev_seeder.dart'},
        'lib/app/di/app_di.dart': {'lib/dev_tools/seeders/dev_seeder.dart'},
      };

      expect(devToolsViolations(graph), [
        'lib/app/di/app_di.dart → lib/dev_tools/seeders/dev_seeder.dart',
      ]);
    });

    test('rule 7 flags freerasp imported outside its adapter', () {
      final PackageImports imports = {
        'lib/core/infrastructure/security/free_rasp_security_monitor.dart': {
          'freerasp',
        },
        'lib/main.dart': {'flutter', 'freerasp'},
      };

      expect(isolatedPackageViolations(imports), [
        'lib/main.dart → package:freerasp',
      ]);
    });
  });
}
