import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/error_logger.dart';
import 'package:running/core/domain/notifications/notification_service.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_constants.dart';

import '../../../../../helpers/fake_error_logger.dart';
import '../../../../../helpers/fake_notification_service.dart';

void main() {
  final DateTime startedAt = DateTime.utc(2026, 12, 19, 7);
  DateTime minutesAfterStart(int minutes) =>
      startedAt.add(Duration(minutes: minutes));

  late DateTime now;
  late FakeNotificationService notifications;
  late FakeErrorLogger logger;
  late RunNotifier notifier;

  final ActiveRunSession running = ActiveRunSession(
    id: AppUuid('session-id'),
    userId: AppUuid('user-id'),
    segments: startTimeline(startedAt),
  );

  /// Corrió 10 minutos, pausó 5 y sigue en pausa: 10 minutos activos.
  ActiveRunSession pausedAfterTenMinutes() =>
      pauseRunSession(session: running, pausedAt: minutesAfterStart(10));

  /// Corrió 10, pausó 5 y volvió a correr: 10 minutos activos al reanudar.
  ActiveRunSession resumedAfterAPause() => resumeRunSession(
    session: pausedAfterTenMinutes(),
    resumedAt: minutesAfterStart(15),
  );

  OngoingNotification? shown() => notifications.visible.values.singleOrNull;

  setUp(() {
    now = minutesAfterStart(10);
    notifications = FakeNotificationService();
    logger = FakeErrorLogger();
    notifier = RunNotifier(
      service: notifications,
      getCurrentTime: () => now,
      errorLogger: logger,
    );
  });

  group('RunNotifier.show', () {
    test('a running run counts from now minus the active time', () async {
      await notifier.show(running);

      expect(shown()?.title, kRunNotificationStrings.runningTitle);
      expect(shown()?.chronometerStartsAt, startedAt);
      expect(shown()?.tapPayload, kRunNotificationPayload);
    });

    test('the chronometer skips the time spent paused', () async {
      now = minutesAfterStart(15);

      await notifier.show(resumedAfterAPause());

      // 10 minutos activos a los 15 del inicio: cuenta desde el minuto 5.
      expect(shown()?.chronometerStartsAt, minutesAfterStart(5));
    });

    test('a paused run shows the active time without a chronometer', () async {
      now = minutesAfterStart(12);

      await notifier.show(pausedAfterTenMinutes());

      expect(shown()?.title, kRunNotificationStrings.pausedTitle);
      expect(shown()?.body, pausedNotificationBodyFor('10:00'));
      expect(shown()?.chronometerStartsAt, isNull);
    });

    test('updates the same notification instead of adding one', () async {
      await notifier.show(running);
      await notifier.show(pausedAfterTenMinutes());

      expect(notifications.visible, hasLength(1));
      expect(shown()?.title, kRunNotificationStrings.pausedTitle);
    });
  });

  group('RunNotifier.showAfterAskingPermission', () {
    test('shows the run when the permission is granted', () async {
      await notifier.showAfterAskingPermission(running);

      expect(notifications.permissionRequests, 1);
      expect(shown()?.title, kRunNotificationStrings.runningTitle);
    });

    test('shows nothing and logs nothing without permission', () async {
      notifications.isPermissionGranted = false;

      await notifier.showAfterAskingPermission(running);

      expect(notifications.visible, isEmpty);
      expect(logger.records, isEmpty);
    });
  });

  group('RunNotifier.clear', () {
    test('removes the notification', () async {
      await notifier.show(running);

      await notifier.clear();

      expect(notifications.visible, isEmpty);
    });
  });

  group('RunNotifier when the system fails', () {
    test('logs the error and does not throw', () async {
      notifications.errorOnShow = StateError('plugin failed');

      await notifier.show(running);

      expect(logger.records, hasLength(1));
      expect(logger.records.single.source, ErrorSource.notification);
    });
  });
}
