import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/domain/types/unknown_type.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../../helpers/fake_error_logger.dart';
import '../../../../../helpers/fake_notification_service.dart';

void main() {
  final AppUuid userId = AppUuid('3f1c2a5e-8d4b-4c7a-9e2f-1a2b3c4d5e6f');
  final User user = User(
    id: userId,
    name: 'Runner',
    virtualCoins: 0,
    currentStreak: 0,
    highestStreak: 0,
    isPremium: false,
  );
  final DateTime tapTime = DateTime.utc(2026, 12, 19, 7);

  late DateTime now;
  late ActiveRunSession? storedSession;
  late List<Unknown> startCalls;
  late bool startFails;
  late User? storedUser;
  late FakeNotificationService notifications;
  late FakeErrorLogger logger;
  late RunReadyController controller;

  ActiveRunSession sessionStartedAt(DateTime startedAt) => ActiveRunSession(
    id: AppUuid('session-id'),
    userId: userId,
    segments: startTimeline(startedAt),
  );

  setUp(() {
    notifications = FakeNotificationService();
    logger = FakeErrorLogger();
    now = tapTime;
    storedSession = null;
    startCalls = [];
    startFails = false;
    storedUser = user;
    controller = RunReadyController(
      getActiveRunSession: (_) async => storedSession,
      startRunSession: (rawData) async {
        startCalls.add(rawData);
        if (startFails) {
          throw CustomError.internalServer(
            message: kUserErrorMessages.storage,
            path: 'test',
          );
        }
        return sessionStartedAt(
          rawData[StartRunSessionDto.startedAtKey] as DateTime,
        );
      },
      getUser: (_) async => storedUser,
      getCurrentTime: () => now,
      runNotifier: RunNotifier(
        service: notifications,
        getCurrentTime: () => now,
        errorLogger: logger,
      ),
      errorLogger: logger,
    );
  });
  tearDown(() => controller.dispose());

  group('RunReadyController.loadActiveSession', () {
    test('finds the run in progress', () async {
      storedSession = sessionStartedAt(tapTime);

      await controller.loadActiveSession();

      expect(controller.data?.id, storedSession!.id);
    });

    test('stays ready when there is no run in progress', () async {
      await controller.loadActiveSession();

      expect(controller.data, isNull);
      expect(controller.isLoading, isFalse);
    });
  });

  group('RunReadyController.start', () {
    test('starts the run with the user and the tap time', () async {
      await controller.start();

      expect(controller.data?.startedAt, tapTime);
      expect(startCalls.single, {
        StartRunSessionDto.userIdKey: userId.value,
        StartRunSessionDto.startedAtKey: tapTime,
      });
    });

    test(
      'keeps the ready state and shows the error when saving fails',
      () async {
        startFails = true;

        await controller.start();

        expect(controller.data, isNull);
        expect(controller.errorMessage, kUserErrorMessages.storage);
      },
    );

    test('retries with the original tap time', () async {
      startFails = true;
      await controller.start();
      now = tapTime.add(const Duration(seconds: 30));
      startFails = false;

      await controller.retry();

      expect(controller.data?.startedAt, tapTime);
      expect(controller.errorMessage, isNull);
      expect(startCalls.map((call) => call[StartRunSessionDto.startedAtKey]), [
        tapTime,
        tapTime,
      ]);
    });

    test('does not start without an account', () async {
      storedUser = null;

      await controller.start();

      expect(controller.data, isNull);
      expect(controller.errorMessage, isNotNull);
      expect(startCalls, isEmpty);
    });
  });

  group('RunReadyController notification', () {
    test('asks for the permission and shows the run after starting', () async {
      await controller.start();
      await pumpEventQueue();

      expect(notifications.permissionRequests, 1);
      expect(notifications.visible, hasLength(1));
    });

    test('starts the run without the permission', () async {
      notifications.isPermissionGranted = false;

      await controller.start();
      await pumpEventQueue();

      expect(controller.data, isNotNull);
      expect(controller.errorMessage, isNull);
      expect(notifications.visible, isEmpty);
    });

    test('shows nothing when the start fails', () async {
      startFails = true;

      await controller.start();
      await pumpEventQueue();

      expect(notifications.permissionRequests, 0);
      expect(notifications.visible, isEmpty);
    });
  });
}
