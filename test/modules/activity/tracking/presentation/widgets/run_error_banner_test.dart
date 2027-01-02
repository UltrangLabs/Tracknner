import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_keys.dart';
import 'package:running/modules/activity/tracking/presentation/widgets/run_error_banner.dart';

void main() {
  testWidgets('shows the message and retries on tap', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RunErrorBanner(
            message: kUserErrorMessages.storage,
            onRetry: () => retries++,
          ),
        ),
      ),
    );

    expect(find.text(kUserErrorMessages.storage), findsOneWidget);

    await tester.tap(find.byKey(TrackingKeys.retryButton));

    expect(retries, 1);
  });
}
