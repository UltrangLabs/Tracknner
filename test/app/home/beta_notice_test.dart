import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/home/constants/home_constants.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/home/widgets/beta_notice.dart';

void main() {
  testWidgets('BetaNotice says the app is in beta', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BetaNotice())),
    );

    expect(find.byKey(HomeKeys.betaNotice), findsOneWidget);
    expect(find.text(kHomeStrings.betaNoticeTitle), findsOneWidget);
    expect(find.text(kHomeStrings.betaNoticeMessage), findsOneWidget);
  });
}
