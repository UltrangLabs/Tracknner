import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_helpers.dart';

/// Un cuadro de las pruebas que mantienen o arrastran un control.
const Duration kHoldFrame = Duration(milliseconds: 50);
const Duration _holdMargin = Duration(milliseconds: 400);

/// Avanza [duration] cuadro a cuadro, para que corran las animaciones.
Future<void> holdFor(WidgetTester tester, Duration duration) async {
  for (var elapsed = Duration.zero; elapsed < duration; elapsed += kHoldFrame) {
    await tester.pump(kHoldFrame);
  }
}

/// Mantiene presionado el control [key] un poco más que [holdDuration].
Future<void> holdControl(
  WidgetTester tester,
  Key key,
  Duration holdDuration,
) async {
  // En pantallas chicas el control puede quedar bajo el borde visible.
  await scrollUntilTappable(tester, find.byKey(key));
  final gesture = await tester.startGesture(tester.getCenter(find.byKey(key)));
  await holdFor(tester, holdDuration + _holdMargin);
  await gesture.up();
  await tester.pump();
}

/// Empieza a arrastrar desde [start] tras mantenerlo presionado
/// [holdDuration], para los controles que se deslizan.
Future<TestGesture> startHeldGesture(
  WidgetTester tester,
  Offset start,
  Duration holdDuration,
) async {
  final gesture = await tester.startGesture(start);
  await holdFor(tester, holdDuration + _holdMargin);
  return gesture;
}
