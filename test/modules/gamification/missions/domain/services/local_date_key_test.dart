import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/gamification/missions/domain/services/local_date_key.dart';

void main() {
  group('localDateKeyFor', () {
    test('formats the local day with two-digit month and day', () {
      expect(localDateKeyFor(DateTime(2026, 3, 7, 10)), '2026-03-07');
    });

    test('one minute before and after local midnight are different days', () {
      expect(localDateKeyFor(DateTime(2026, 12, 26, 23, 59)), '2026-12-26');
      expect(localDateKeyFor(DateTime(2027, 1, 1, 0, 1)), '2027-01-01');
    });

    test('a UTC moment counts the local day of the phone', () {
      final DateTime lateLocalNight = DateTime(2026, 12, 26, 23, 50);

      expect(localDateKeyFor(lateLocalNight.toUtc()), '2026-12-26');
    });
  });
}
