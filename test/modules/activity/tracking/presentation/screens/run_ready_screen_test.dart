import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../../helpers/fake_error_logger.dart';
import '../../../../../helpers/fake_notification_service.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 19, 7);
  final User user = User(
    id: AppUuid('3f1c2a5e-8d4b-4c7a-9e2f-1a2b3c4d5e6f'),
    name: 'Runner',
    virtualCoins: 0,
    currentStreak: 0,
    highestStreak: 0,
    isPremium: false,
  );

  late ActiveRunSession? storedSession;
  late int starts;
  late int entries;

  ActiveRunSession newSession() => ActiveRunSession(
    id: AppUuid('session-id'),
    userId: user.id,
    segments: startTimeline(now),
  );

  RunReadyController createController() => RunReadyController(
    getActiveRunSession: (_) async => storedSession,
    startRunSession: (_) async {
      starts++;
      return newSession();
    },
    getUser: (_) async => user,
    getCurrentTime: () => now,
    runNotifier: RunNotifier(
      service: FakeNotificationService(),
      getCurrentTime: () => now,
      errorLogger: FakeErrorLogger(),
    ),
    errorLogger: FakeErrorLogger(),
  );

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RunReadyScreen(
          onRunInProgress: () => entries++,
          controllerFactory: createController,
          companionBuilder: (_, state) => Text('companion:${state.name}'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  setUp(() {
    storedSession = null;
    starts = 0;
    entries = 0;
  });

  group('RunReadyScreen', () {
    testWidgets('stays ready at 00:00 when there is no run', (tester) async {
      await pumpScreen(tester);

      expect(find.text('00:00'), findsOneWidget);
      expect(find.text('companion:ready'), findsOneWidget);
      expect(entries, 0);
    });

    testWidgets('enters the run in progress once', (tester) async {
      storedSession = newSession();

      await pumpScreen(tester);
      await tester.pump();

      expect(entries, 1);
      expect(find.text('00:00'), findsOneWidget);
    });

    testWidgets('starts a run and enters it', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.byKey(TrackingKeys.startButton));
      await tester.pump();
      await tester.pump();

      expect(starts, 1);
      expect(entries, 1);
    });
  });
}
