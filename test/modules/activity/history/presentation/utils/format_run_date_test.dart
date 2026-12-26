import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/activity/history/presentation/utils/format_run_date.dart';

void main() {
  group('formatRunDate', () {
    test('writes the weekday, day and month in Spanish', () {
      expect(formatRunDate(DateTime(2026, 12, 14)), 'Lunes 14 de diciembre');
      expect(formatRunDate(DateTime(2027, 1, 3)), 'Domingo 3 de enero');
    });
  });

  group('formatRunTimeRange', () {
    test('writes both times with two digits', () {
      expect(
        formatRunTimeRange(
          start: DateTime(2026, 12, 14, 7, 5),
          end: DateTime(2026, 12, 14, 7, 35),
        ),
        '07:05 – 07:35',
      );
    });

    test('works across midnight', () {
      expect(
        formatRunTimeRange(
          start: DateTime(2026, 12, 14, 23, 50),
          end: DateTime(2026, 12, 15, 0, 20),
        ),
        '23:50 – 00:20',
      );
    });
  });
}
