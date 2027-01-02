import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/security/security_threat.dart';
import 'package:running/core/infrastructure/security/free_rasp_security_monitor.dart';

void main() {
  group('threatCallbackFor', () {
    late List<SecurityThreat> threats;

    setUp(() => threats = []);

    test('turns each freeRASP warning into its threat', () {
      final callback = threatCallbackFor(threats.add);

      final Map<void Function()?, SecurityThreat> expected = {
        callback.onAppIntegrity: SecurityThreat.appIntegrity,
        callback.onHooks: SecurityThreat.hooks,
        callback.onDebug: SecurityThreat.debugger,
        callback.onObfuscationIssues: SecurityThreat.obfuscationIssues,
        callback.onPrivilegedAccess: SecurityThreat.privilegedAccess,
        callback.onSimulator: SecurityThreat.simulator,
        callback.onUnofficialStore: SecurityThreat.unofficialStore,
        callback.onMultiInstance: SecurityThreat.multiInstance,
        callback.onBootloader: SecurityThreat.bootloader,
        callback.onAutomation: SecurityThreat.automation,
        callback.onDevMode: SecurityThreat.devMode,
        callback.onAdbEnabled: SecurityThreat.adbEnabled,
        callback.onTimeSpoofing: SecurityThreat.timeSpoofing,
        callback.onLocationSpoofing: SecurityThreat.locationSpoofing,
      };

      for (final entry in expected.entries) {
        threats.clear();
        entry.key!();

        expect(threats, [entry.value]);
      }
      expect(expected.values.toSet(), SecurityThreat.values.toSet());
    });

    test('leaves the checks the app does not use without a callback', () {
      final callback = threatCallbackFor(threats.add);

      expect(callback.onPasscode, isNull);
      expect(callback.onSystemVPN, isNull);
      expect(callback.onUnsecureWifi, isNull);
      expect(callback.onSecureHardwareNotAvailable, isNull);
      expect(callback.onScreenshot, isNull);
      expect(callback.onScreenRecording, isNull);
      expect(callback.onMalware, isNull);
      expect(callback.onOngoingCall, isNull);
    });
  });
}
