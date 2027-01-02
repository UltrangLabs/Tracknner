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

/// Desplaza hasta [finder] y espera a que se pueda tocar. La pantalla puede
/// seguir creciendo después de mostrarlo (por ejemplo, al cargar una imagen)
/// y empujarlo fuera de la vista, así que se reintenta hasta que quede a mano.
Future<void> scrollUntilTappable(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = _defaultTimeout,
}) async {
  final Finder tappable = finder.hitTestable();
  final deadline = DateTime.now().add(timeout);

  while (true) {
    await tester.ensureVisible(finder);
    await tester.pump(_pumpInterval);
    if (tappable.evaluate().isNotEmpty) return;
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure(
        'Tiempo agotado (${timeout.inSeconds}s) esperando que se pueda tocar: '
        '${finder.describeMatch(Plurality.one)}',
      );
    }
  }
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await scrollUntilTappable(tester, finder);
  await tester.tap(finder);
}
