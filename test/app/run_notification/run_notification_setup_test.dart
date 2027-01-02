import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:running/app/router/constants/routes_path_constant.dart';
import 'package:running/app/run_notification/run_notification_setup.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/notifications/notification_service.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_constants.dart';

import '../../helpers/fake_notification_service.dart';
import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  FakeNotificationService notifications() =>
      sl<NotificationService>() as FakeNotificationService;

  GoRouter createRouter() => GoRouter(
    routes: [
      GoRoute(path: kRoutesPath.dashboard, builder: (_, _) => const SizedBox()),
      GoRoute(
        path: kRoutesPath.carreraSesion,
        builder: (_, _) => const SizedBox(),
      ),
    ],
  );

  String currentPath(GoRouter router) =>
      router.routeInformationProvider.value.uri.path;

  Future<void> startRun() async {
    final user = await seedUser();
    await sl<ExecuteStartRunSessionUseCase>(
      instanceName: startRunSessionActionName,
    )({
      StartRunSessionDto.userIdKey: user.id.value,
      StartRunSessionDto.startedAtKey: DateTime.now().toUtc().subtract(
        const Duration(minutes: 5),
      ),
    });
  }

  Future<void> finishRun() {
    return sl<ExecuteFinishRunSessionUseCase>()({
      RunSessionActionDto.tappedAtKey: DateTime.now().toUtc(),
    });
  }

  group('initialLocationFromNotification', () {
    test('opens the session when the notification launched the app', () async {
      notifications().payloadThatLaunchedApp = kRunNotificationPayload;

      expect(
        await initialLocationFromNotification(),
        kRoutesPath.carreraSesion,
      );
    });

    test('opens the home otherwise', () async {
      expect(await initialLocationFromNotification(), kRoutesPath.dashboard);
    });
  });

  group('setUpRunNotification', () {
    test('shows the recovered run again', () async {
      await startRun();

      await setUpRunNotification(createRouter());

      expect(
        notifications().visible.values.single.title,
        kRunNotificationStrings.runningTitle,
      );
    });

    test('removes a notification left from a finished run', () async {
      await startRun();
      await setUpRunNotification(createRouter());
      await finishRun();

      await setUpRunNotification(createRouter());

      expect(notifications().visible, isEmpty);
    });

    test('does not stop the app start when the system fails', () async {
      await startRun();
      notifications().errorOnShow = StateError('plugin failed');

      await expectLater(setUpRunNotification(createRouter()), completes);
    });

    test('a tap on the run notification opens the session', () async {
      final GoRouter router = createRouter();
      await setUpRunNotification(router);

      notifications().onTap!(kRunNotificationPayload);

      expect(currentPath(router), kRoutesPath.carreraSesion);
    });

    test('a tap on an unknown notification keeps the screen', () async {
      final GoRouter router = createRouter();
      await setUpRunNotification(router);

      notifications().onTap!('unknown');

      expect(currentPath(router), kRoutesPath.dashboard);
    });
  });
}
