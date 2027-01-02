import 'package:flutter_test/flutter_test.dart';

/// Mantiene el gesto avanzando el tiempo en cuadros cortos, como en el
/// teléfono: un solo `pump` largo dibuja un cuadro, y una animación recién
/// iniciada aún no habría empezado a contar.
Future<void> holdFor(WidgetTester tester, Duration duration) async {
  const Duration frame = Duration(milliseconds: 50);

  for (var elapsed = Duration.zero; elapsed < duration; elapsed += frame) {
    await tester.pump(frame);
  }
}
