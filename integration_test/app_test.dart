import 'package:flutter_test/flutter_test.dart';

import 'app/flows/feed_pet_flow_test.dart' as feed_pet_flow;
import 'app/flows/onboarding_flow_test.dart' as onboarding_flow;
import 'app/flows/returning_user_flow_test.dart' as returning_user_flow;
import 'app/flows/run_closing_flow_test.dart' as run_closing_flow;
import 'helpers/test_app.dart';
import 'modules/activity/history/run_history_flow_test.dart'
    as run_history_flow;
import 'modules/activity/tracking/run_session_flow_test.dart'
    as run_session_flow;

void main() {
  useIntegrationTestApp();

  group('profile', () {
    onboarding_flow.main();
    returning_user_flow.main();
  });

  group('activity', () {
    run_session_flow.main();
    run_history_flow.main();
  });

  group('app', () {
    run_closing_flow.main();
    feed_pet_flow.main();
  });
}
