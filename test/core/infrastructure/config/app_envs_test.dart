import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/infrastructure/config/app_envs.dart';

void main() {
  const String databaseName = 'tracknner_test.db';
  const String seedScenario = 'pet-progression.near-level-up';
  const String certHashes = 'aGFzaDE=, aGFzaDI=';
  const String watcherMail = 'security@example.com';

  group('missingEnvsFor', () {
    for (final environment in AppEnvs.supportedEnvironments) {
      test('accepts $environment with a database name', () {
        expect(
          AppEnvs.missingEnvsFor(
            environment: environment,
            databaseName: databaseName,
            certHashes: certHashes,
            watcherMail: watcherMail,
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

    test('asks prod for the protection settings', () {
      expect(
        AppEnvs.missingEnvsFor(
          environment: AppEnvs.prodEnvironment,
          databaseName: databaseName,
          certHashes: ' , ',
        ),
        ['SECURITY_CERT_HASHES', 'SECURITY_WATCHER_MAIL'],
      );
    });

    test('does not ask dev for the protection settings', () {
      expect(
        AppEnvs.missingEnvsFor(
          environment: AppEnvs.devEnvironment,
          databaseName: databaseName,
        ),
        isEmpty,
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

  test('certHashListFrom splits the hashes and drops blanks', () {
    expect(AppEnvs.certHashListFrom(certHashes), ['aGFzaDE=', 'aGFzaDI=']);
    expect(AppEnvs.certHashListFrom(''), isEmpty);
  });
}
