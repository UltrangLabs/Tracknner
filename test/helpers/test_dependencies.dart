import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/di/app_di.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fake_notification_service.dart';

void useTestDependencies() {
  setUp(
    () => initAppDependencies(
      inMemoryDatabasePath,
      notificationService: FakeNotificationService(),
    ),
  );
  tearDown(resetAppDependencies);
}
