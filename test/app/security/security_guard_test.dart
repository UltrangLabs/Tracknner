import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/security/security_guard.dart';
import 'package:running/core/domain/errors/error_logger.dart';
import 'package:running/core/domain/security/security_monitor.dart';
import 'package:running/core/domain/security/security_threat.dart';

import '../../helpers/fake_error_logger.dart';

/// Monitor que avisa las amenazas que el test le pide.
class _FakeSecurityMonitor implements SecurityMonitor {
  SecurityThreatListener? _onThreat;

  void detect(SecurityThreat threat) => _onThreat!(threat);

  @override
  Future<void> start({required SecurityThreatListener onThreat}) async {
    _onThreat = onThreat;
  }
}

void main() {
  late _FakeSecurityMonitor monitor;
  late FakeErrorLogger errorLogger;
  late int blocks;

  SecurityGuard buildGuard({bool allowSideload = false}) {
    return SecurityGuard(
      monitor: monitor,
      errorLogger: errorLogger,
      allowSideload: allowSideload,
      onBlock: () => blocks++,
    );
  }

  setUp(() {
    monitor = _FakeSecurityMonitor();
    errorLogger = FakeErrorLogger();
    blocks = 0;
  });

  test('records every threat with the security source', () async {
    final guard = buildGuard();
    await guard.start();

    monitor.detect(SecurityThreat.devMode);

    expect(errorLogger.records, hasLength(1));
    expect(errorLogger.records.single.source, ErrorSource.security);
    expect(
      (errorLogger.records.single.error as SecurityThreatDetected).threat,
      SecurityThreat.devMode,
    );
    expect(blocks, 0);
    expect(guard.isBlocked, isFalse);
  });

  test('blocks once when a blocking threat arrives', () async {
    final guard = buildGuard();
    await guard.start();

    monitor.detect(SecurityThreat.hooks);
    monitor.detect(SecurityThreat.privilegedAccess);

    expect(blocks, 1);
    expect(guard.isBlocked, isTrue);
    expect(errorLogger.records, hasLength(2));
  });

  test('the local APK is not blocked for an install outside Play', () async {
    final guard = buildGuard(allowSideload: true);
    await guard.start();

    monitor.detect(SecurityThreat.unofficialStore);

    expect(blocks, 0);
    expect(errorLogger.records, hasLength(1));
  });

  test('block works without a threat and only once', () {
    final guard = buildGuard();

    guard.block();
    guard.block();

    expect(blocks, 1);
    expect(guard.isBlocked, isTrue);
  });
}
