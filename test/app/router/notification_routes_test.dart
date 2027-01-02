import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/router/constants/routes_path_constant.dart';
import 'package:running/app/router/notification_routes.dart';
import 'package:running/modules/activity/activity_module.dart';

void main() {
  group('routeForNotificationPayload', () {
    test('the run notification opens the active session', () {
      expect(
        routeForNotificationPayload(kRunNotificationPayload),
        kRoutesPath.carreraSesion,
      );
    });

    test('an unknown payload opens nothing', () {
      expect(routeForNotificationPayload('unknown'), isNull);
      expect(routeForNotificationPayload(null), isNull);
    });
  });
}
