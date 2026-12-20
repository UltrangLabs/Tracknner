import 'package:flutter_test/flutter_test.dart';

// En CI se sube con E2E_TIMEOUT_SECONDS (.env.test) para runners y emuladores lentos.
const int _timeoutSeconds = int.fromEnvironment(
  'E2E_TIMEOUT_SECONDS',
  defaultValue: 10,
);
const Duration _defaultTimeout = Duration(seconds: _timeoutSeconds);
const Duration _pumpInterval = Duration(milliseconds: 100);

Future<void> pumpUntil(
  WidgetTester tester, {
  required bool Function() condition,
  required String description,
  Duration timeout = _defaultTimeout,
}) async {
  final deadline = DateTime.now().add(timeout);

  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure(
        'Tiempo agotado (${timeout.inSeconds}s) esperando: $description',
      );
    }
    await tester.pump(_pumpInterval);
  }
}

Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = _defaultTimeout,
}) {
  return pumpUntil(
    tester,
    condition: () => finder.evaluate().isNotEmpty,
    description: finder.describeMatch(Plurality.one),
    timeout: timeout,
  );
}

Future<void> pumpUntilGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = _defaultTimeout,
}) {
  return pumpUntil(
    tester,
    condition: () => finder.evaluate().isEmpty,
    description: 'que desaparezca ${finder.describeMatch(Plurality.one)}',
    timeout: timeout,
  );
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
}
