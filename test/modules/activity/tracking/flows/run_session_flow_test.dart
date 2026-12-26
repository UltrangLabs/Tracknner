import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  ExecuteStartRunSessionUseCase startRunSession() =>
      sl<ExecuteStartRunSessionUseCase>();
  ExecuteFinishRunSessionUseCase finishRunSession() =>
      sl<ExecuteFinishRunSessionUseCase>();

  group('StartRunSession → FinishRunSession', () {
    test('finishes the same session with a consistent duration', () async {
      final activeSession = await startRunSession()(AppUuid('user-id'));

      final session = await finishRunSession()(activeSession);

      expect(activeSession.startedAt.isUtc, isTrue);
      expect(session.id, activeSession.id);
      expect(session.startedAt, activeSession.startedAt);
      expect(session.endedAt.isUtc, isTrue);
      expect(session.endedAt.isBefore(session.startedAt), isFalse);
      expect(session.duration, session.endedAt.difference(session.startedAt));
    });

    test('starts each session with a different id', () async {
      final first = await startRunSession()(AppUuid('user-id'));
      final second = await startRunSession()(AppUuid('user-id'));

      expect(first.id, isNot(second.id));
    });

    test('rejects finishing a session that starts in the future', () async {
      final futureSession = ActiveRunSession(
        id: generateUuidV4(),
        userId: AppUuid('user-id'),
        segments: startTimeline(
          DateTime.now().toUtc().add(const Duration(hours: 1)),
        ),
      );

      await expectLater(
        finishRunSession()(futureSession),
        throwsValidationError('endedAt'),
      );
    });
  });
}
