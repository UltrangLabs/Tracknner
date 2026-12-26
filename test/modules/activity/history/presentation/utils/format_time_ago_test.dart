import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/activity/history/presentation/constants/history_constants.dart';
import 'package:running/modules/activity/history/presentation/utils/format_time_ago.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 26, 18);
  String ago(Duration elapsed) =>
      formatTimeAgo(since: now.subtract(elapsed), now: now);

  group('formatTimeAgo', () {
    test('just now under a minute', () {
      expect(ago(const Duration(seconds: 59)), kTimeAgoStrings.justNow);
    });

    test('minutes under an hour', () {
      expect(ago(const Duration(minutes: 5)), minutesAgoFor(5));
      expect(ago(const Duration(minutes: 59)), minutesAgoFor(59));
    });

    test('hours under a day', () {
      expect(ago(const Duration(hours: 2)), hoursAgoFor(2));
      expect(ago(const Duration(hours: 23, minutes: 59)), hoursAgoFor(23));
    });

    test('yesterday between one and two days', () {
      expect(ago(const Duration(days: 1, hours: 5)), kTimeAgoStrings.yesterday);
    });

    test('days from two days on', () {
      expect(ago(const Duration(days: 2)), daysAgoFor(2));
      expect(ago(const Duration(days: 9)), daysAgoFor(9));
    });
  });
}
