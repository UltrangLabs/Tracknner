import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/history/presentation/constants/history_constants.dart';

import '../../../../../helpers/fake_error_logger.dart';

void main() {
  final DateTime monday = DateTime.utc(2026, 12, 14, 12);
  late List<RunRecord> storedRuns;
  late bool fails;

  RunRecord runOn(int dayOffset, {required int minutes, AppUuid? petId}) {
    final DateTime startedAt = monday.add(Duration(days: dayOffset));
    return RunRecord(
      id: AppUuid('run-$dayOffset'),
      startedAt: startedAt,
      endedAt: startedAt.add(Duration(minutes: minutes + 5)),
      activeDuration: Duration(minutes: minutes),
      earnedCoins: 10,
      distanceMeters: 0,
      petId: petId,
    );
  }

  RunHistoryController createController() => RunHistoryController(
    getRunHistory: (_) async {
      if (fails) {
        throw CustomError.internalServer(
          message: kUserErrorMessages.storage,
          path: 'test',
        );
      }
      return storedRuns;
    },
    errorLogger: FakeErrorLogger(),
  );

  Future<void> pumpScreen(
    WidgetTester tester, {
    ValueChanged<AppUuid>? onOpenRun,
    Listenable? signal,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RunHistoryScreen(
          onOpenRun: onOpenRun ?? (_) {},
          refreshSignal: signal,
          petBuilder: (_, petId) => Text('pet ${petId.value}'),
          controllerFactory: createController,
        ),
      ),
    );
    await tester.pump();
  }

  setUp(() {
    storedRuns = [];
    fails = false;
  });

  group('RunHistoryScreen', () {
    testWidgets('lists the runs in the given order', (tester) async {
      storedRuns = [runOn(1, minutes: 30), runOn(0, minutes: 20)];

      await pumpScreen(tester);

      expect(find.byKey(HistoryKeys.historyList), findsOneWidget);
      final double newerTop = tester.getTopLeft(find.text('30:00')).dy;
      final double olderTop = tester.getTopLeft(find.text('20:00')).dy;
      expect(newerTop, lessThan(olderTop));
    });

    testWidgets('shows the pet only on runs that had one', (tester) async {
      storedRuns = [
        runOn(1, minutes: 30, petId: AppUuid('pet-id')),
        runOn(0, minutes: 20),
      ];

      await pumpScreen(tester);

      expect(find.text('pet pet-id'), findsOneWidget);
    });

    testWidgets('explains there are no runs yet', (tester) async {
      await pumpScreen(tester);

      expect(find.byKey(HistoryKeys.historyEmpty), findsOneWidget);
    });

    testWidgets('shows a safe message and retries', (tester) async {
      fails = true;
      await pumpScreen(tester);
      expect(find.text(kUserErrorMessages.storage), findsOneWidget);

      fails = false;
      storedRuns = [runOn(0, minutes: 20)];
      await tester.tap(find.byKey(HistoryKeys.retryButton));
      await tester.pump();

      expect(find.text('20:00'), findsOneWidget);
    });

    testWidgets('opens the tapped run', (tester) async {
      storedRuns = [runOn(0, minutes: 20)];
      AppUuid? openedRun;
      await pumpScreen(tester, onOpenRun: (id) => openedRun = id);

      await tester.tap(find.text('20:00'));

      expect(openedRun, AppUuid('run-0'));
    });

    testWidgets('loads again when a run finishes', (tester) async {
      final signal = ValueNotifier<int>(0);
      await pumpScreen(tester, signal: signal);
      expect(find.byKey(HistoryKeys.historyEmpty), findsOneWidget);

      storedRuns = [runOn(0, minutes: 20)];
      signal.value++;
      await tester.pump();

      expect(find.text('20:00'), findsOneWidget);
      signal.dispose();
    });

    testWidgets('has the history title', (tester) async {
      await pumpScreen(tester);

      expect(find.text(kHistoryStrings.title), findsOneWidget);
    });
  });
}
