import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/activity/tracking/presentation/widgets/hold_to_confirm_button.dart';
import 'package:running/shared/theme/app_theme.dart';

import '../../../../../helpers/gesture_helpers.dart';

const Duration _holdDuration = Duration(milliseconds: 800);
const Key _buttonKey = Key('holdButton');

Future<void> _pumpButton(WidgetTester tester, {VoidCallback? onConfirmed}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: HoldToConfirmButton(
            key: _buttonKey,
            holdDuration: _holdDuration,
            onConfirmed: onConfirmed,
            shape: HoldButtonShape.circle,
            color: runControlColor,
            fillColor: primaryColor,
            semanticLabel: 'Pausar',
            child: const Icon(Icons.pause_rounded),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('HoldToConfirmButton', () {
    testWidgets('does not confirm when released early', (tester) async {
      var confirmations = 0;
      await _pumpButton(tester, onConfirmed: () => confirmations++);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_buttonKey)),
      );
      await holdFor(tester, const Duration(milliseconds: 400));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(confirmations, 0);
    });

    testWidgets('confirms once after the full hold', (tester) async {
      var confirmations = 0;
      await _pumpButton(tester, onConfirmed: () => confirmations++);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_buttonKey)),
      );
      await holdFor(tester, _holdDuration * 2);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(confirmations, 1);
    });

    testWidgets('does not confirm while disabled', (tester) async {
      await _pumpButton(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_buttonKey)),
      );
      await holdFor(tester, _holdDuration * 2);
      await gesture.up();
      await tester.pumpAndSettle();

      final ring = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(ring.value, 0);
    });

    testWidgets('does not confirm when disabled during the hold', (
      tester,
    ) async {
      var confirmations = 0;
      await _pumpButton(tester, onConfirmed: () => confirmations++);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_buttonKey)),
      );
      await holdFor(tester, const Duration(milliseconds: 400));
      await _pumpButton(tester);
      await holdFor(tester, _holdDuration);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(confirmations, 0);
    });

    testWidgets('confirms with the accessibility tap action', (tester) async {
      final semantics = tester.ensureSemantics();
      var confirmations = 0;
      await _pumpButton(tester, onConfirmed: () => confirmations++);

      tester.semantics.tap(find.semantics.byLabel('Pausar'));
      await tester.pump();

      expect(confirmations, 1);
      semantics.dispose();
    });
  });
}
