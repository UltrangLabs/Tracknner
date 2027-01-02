import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/infrastructure/config/app_envs.dart';

void main() {
  const String databaseName = 'tracknner_test.db';
  const String seedScenario = 'pet-progression.near-level-up';

  group('missingEnvsFor', () {
    for (final environment in AppEnvs.supportedEnvironments) {
      test('accepts $environment with a database name', () {
        expect(
          AppEnvs.missingEnvsFor(
            environment: environment,
            databaseName: databaseName,
          ),
          isEmpty,
        );
      });
    }

    test('rejects an unknown environment', () {
      expect(
        AppEnvs.missingEnvsFor(
          environment: 'staging',
          databaseName: databaseName,
        ),
        ['ENVIRONMENT'],
      );
    });

    test('reports every missing variable at once', () {
      expect(AppEnvs.missingEnvsFor(environment: '', databaseName: ''), [
        'ENVIRONMENT',
        'databaseName',
      ]);
    });
  });

  group('forbiddenEnvsFor', () {
    test('rejects a seed scenario in prod', () {
      expect(
        AppEnvs.forbiddenEnvsFor(
          environment: AppEnvs.prodEnvironment,
          seedScenario: seedScenario,
        ),
        ['SEED_SCENARIO'],
      );
    });

    test('accepts prod without a seed scenario', () {
      expect(
        AppEnvs.forbiddenEnvsFor(
          environment: AppEnvs.prodEnvironment,
          seedScenario: '',
        ),
        isEmpty,
      );
    });

    test('keeps allowing a seed scenario in dev', () {
      expect(
        AppEnvs.forbiddenEnvsFor(
          environment: AppEnvs.devEnvironment,
          seedScenario: seedScenario,
        ),
        isEmpty,
      );
    });
  });
}
