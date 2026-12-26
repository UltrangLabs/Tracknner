import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/activity/tracking/presentation/utils/format_elapsed.dart';

void main() {
  group('formatElapsed', () {
    test('shows minutes and seconds under one hour', () {
      expect(formatElapsed(Duration.zero), '00:00');
      expect(formatElapsed(const Duration(minutes: 12, seconds: 49)), '12:49');
      expect(formatElapsed(const Duration(minutes: 59, seconds: 59)), '59:59');
    });

    test('adds the hours from the first hour', () {
      expect(formatElapsed(const Duration(hours: 1)), '1:00:00');
      expect(
        formatElapsed(const Duration(hours: 10, minutes: 5, seconds: 3)),
        '10:05:03',
      );
    });

    test('drops the milliseconds instead of rounding', () {
      expect(
        formatElapsed(const Duration(seconds: 59, milliseconds: 999)),
        '00:59',
      );
    });
  });
}
