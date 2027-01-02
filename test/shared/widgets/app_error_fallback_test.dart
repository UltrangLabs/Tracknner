import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/shared/constants/shared_keys.dart';
import 'package:running/shared/widgets/app_error_fallback.dart';

void main() {
  Future<void> pumpFallback(WidgetTester tester, AppErrorFallback fallback) {
    return tester.pumpWidget(MaterialApp(home: Scaffold(body: fallback)));
  }

  group('AppErrorFallback', () {
    testWidgets('hides the retry button without a retry action', (
      tester,
    ) async {
      await pumpFallback(tester, const AppErrorFallback());

      expect(find.byKey(SharedKeys.errorFallback), findsOneWidget);
      expect(find.byKey(SharedKeys.errorRetryButton), findsNothing);
    });

    testWidgets('calls the retry action', (tester) async {
      var retries = 0;

      await pumpFallback(tester, AppErrorFallback(onRetry: () => retries++));
      await tester.tap(find.byKey(SharedKeys.errorRetryButton));

      expect(retries, 1);
    });
  });
}
