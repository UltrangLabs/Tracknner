import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_keys.dart';
import 'package:running/modules/activity/tracking/presentation/widgets/slide_to_unlock.dart';

import '../../../../../helpers/gesture_helpers.dart';

const Duration _holdDuration = Duration(milliseconds: 800);
const double _trackWidth = 320;

Future<void> _pumpSlider(WidgetTester tester, VoidCallback onUnlocked) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: _trackWidth,
            child: SlideToUnlock(
              holdDuration: _holdDuration,
              onUnlocked: onUnlocked,
            ),
          ),
        ),
      ),
    ),
  );
}

Future<TestGesture> _pressThumb(WidgetTester tester) {
  return tester.startGesture(
    tester.getCenter(find.byKey(TrackingKeys.slideToUnlockThumb)),
  );
}

Future<void> _slideInSteps(
  TestGesture gesture,
  WidgetTester tester,
  double dx,
) {
  const int steps = 10;

  return Future.forEach(List.filled(steps, dx / steps), (double step) async {
    await gesture.moveBy(Offset(step, 0));
    await tester.pump();
  });
}

Future<void> _armThumb(WidgetTester tester) {
  return holdFor(tester, _holdDuration + const Duration(milliseconds: 200));
}

void main() {
  group('SlideToUnlock', () {
    testWidgets('does not unlock when slid without holding', (tester) async {
      var unlocks = 0;
      await _pumpSlider(tester, () => unlocks++);

      final gesture = await _pressThumb(tester);
      await _slideInSteps(gesture, tester, _trackWidth);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(unlocks, 0);
    });

    testWidgets('does not unlock when held without sliding', (tester) async {
      var unlocks = 0;
      await _pumpSlider(tester, () => unlocks++);

      final gesture = await _pressThumb(tester);
      await _armThumb(tester);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(unlocks, 0);
    });

    testWidgets('does not unlock when slid only part of the way', (
      tester,
    ) async {
      var unlocks = 0;
      await _pumpSlider(tester, () => unlocks++);
      final startX = tester
          .getCenter(find.byKey(TrackingKeys.slideToUnlockThumb))
          .dx;

      final gesture = await _pressThumb(tester);
      await _armThumb(tester);
      await _slideInSteps(gesture, tester, _trackWidth / 3);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(unlocks, 0);
      expect(
        tester.getCenter(find.byKey(TrackingKeys.slideToUnlockThumb)).dx,
        startX,
      );
    });

    testWidgets('unlocks after holding and sliding to the end', (tester) async {
      var unlocks = 0;
      await _pumpSlider(tester, () => unlocks++);

      final gesture = await _pressThumb(tester);
      await _armThumb(tester);
      await _slideInSteps(gesture, tester, _trackWidth);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(unlocks, 1);
    });

    testWidgets('locks again after holding and lifting the finger', (
      tester,
    ) async {
      var unlocks = 0;
      await _pumpSlider(tester, () => unlocks++);
      final hold = await _pressThumb(tester);
      await _armThumb(tester);
      await hold.up();
      await tester.pumpAndSettle();

      final swipe = await _pressThumb(tester);
      await _slideInSteps(swipe, tester, _trackWidth);
      await swipe.up();
      await tester.pumpAndSettle();

      expect(unlocks, 0);
    });

    testWidgets('does not arm while the finger keeps moving', (tester) async {
      var unlocks = 0;
      await _pumpSlider(tester, () => unlocks++);

      final gesture = await _pressThumb(tester);
      await gesture.moveBy(const Offset(30, 0));
      await holdFor(tester, _holdDuration * 2);
      await _slideInSteps(gesture, tester, _trackWidth);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(unlocks, 0);
    });
  });
}
