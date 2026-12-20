import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';
import 'modules/profile/flows/onboarding_flow_test.dart' as onboarding_flow;
import 'modules/profile/flows/returning_user_flow_test.dart'
    as returning_user_flow;

void main() {
  useIntegrationTestApp();

  group('profile', () {
    onboarding_flow.main();
    returning_user_flow.main();
  });
}
