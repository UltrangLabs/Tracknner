import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../../../../helpers/custom_error_matchers.dart';

void main() {
  group('calculateRunDuration', () {
    test('returns the difference between start and end', () {
      final startedAt = DateTime.utc(2026, 12, 19, 7);
      final endedAt = DateTime.utc(2026, 12, 19, 7, 15, 30);

      final duration = calculateRunDuration(
        startedAt: startedAt,
        endedAt: endedAt,
      );

      expect(duration, const Duration(minutes: 15, seconds: 30));
    });

    test('returns zero when start and end are the same instant', () {
      final instant = DateTime.utc(2026, 12, 19, 7);

      final duration = calculateRunDuration(
        startedAt: instant,
        endedAt: instant,
      );

      expect(duration, Duration.zero);
    });

    test('compares instants regardless of the time zone', () {
      final startedAt = DateTime.utc(2026, 12, 19, 7);
      final endedAt = startedAt.add(const Duration(minutes: 10)).toLocal();

      final duration = calculateRunDuration(
        startedAt: startedAt,
        endedAt: endedAt,
      );

      expect(duration, const Duration(minutes: 10));
    });

    test('rejects an end before the start', () {
      final startedAt = DateTime.utc(2026, 12, 19, 7);
      final endedAt = startedAt.subtract(const Duration(seconds: 1));

      expect(
        () => calculateRunDuration(startedAt: startedAt, endedAt: endedAt),
        throwsValidationError('endedAt'),
      );
    });
  });
}
