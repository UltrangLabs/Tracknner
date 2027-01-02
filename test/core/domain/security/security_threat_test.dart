import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/security/security_threat.dart';

void main() {
  group('reactionFor', () {
    test('blocks the threats that tamper with or inspect the app', () {
      for (final threat in kBlockingThreats) {
        expect(
          reactionFor(threat, allowSideload: false),
          SecurityReaction.block,
          reason: threat.name,
        );
      }
    });

    test('only records the rest, to keep real users in', () {
      final recordOnly = SecurityThreat.values.toSet().difference(
        kBlockingThreats,
      );

      expect(recordOnly, {
        SecurityThreat.multiInstance,
        SecurityThreat.bootloader,
        SecurityThreat.automation,
        SecurityThreat.devMode,
        SecurityThreat.adbEnabled,
        SecurityThreat.timeSpoofing,
        SecurityThreat.locationSpoofing,
      });
      for (final threat in recordOnly) {
        expect(
          reactionFor(threat, allowSideload: false),
          SecurityReaction.record,
          reason: threat.name,
        );
      }
    });

    test('the local APK only records an install outside Play', () {
      expect(
        reactionFor(SecurityThreat.unofficialStore, allowSideload: true),
        SecurityReaction.record,
      );
      expect(
        reactionFor(SecurityThreat.appIntegrity, allowSideload: true),
        SecurityReaction.block,
      );
    });
  });
}
