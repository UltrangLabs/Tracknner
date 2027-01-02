import 'package:flutter_test/flutter_test.dart';
import 'package:running/shared/constants/error_fallback_constants.dart';
import 'package:running/shared/constants/shared_keys.dart';
import 'package:running/shared/widgets/security_blocked_app.dart';

void main() {
  testWidgets('shows the security message without a retry button', (
    tester,
  ) async {
    await tester.pumpWidget(const SecurityBlockedApp());

    expect(find.byKey(SharedKeys.securityBlocked), findsOneWidget);
    expect(find.text(kSecurityBlockedStrings.message), findsOneWidget);
    expect(find.byKey(SharedKeys.errorRetryButton), findsNothing);
  });
}
