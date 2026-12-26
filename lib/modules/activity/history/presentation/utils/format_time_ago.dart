import '../constants/history_constants.dart';

const int _daysForYesterday = 1;

/// Cuánto pasó desde [since] hasta [now]: «hace un momento», «hace 5 min»,
/// «hace 2 h», «ayer» o «hace 3 días». Cuenta tiempo transcurrido, no días
/// del calendario.
String formatTimeAgo({required DateTime since, required DateTime now}) {
  final Duration elapsed = now.difference(since);

  if (elapsed.inMinutes < 1) {
    return kTimeAgoStrings.justNow;
  }
  if (elapsed.inHours < 1) {
    return minutesAgoFor(elapsed.inMinutes);
  }
  if (elapsed.inDays < 1) {
    return hoursAgoFor(elapsed.inHours);
  }
  if (elapsed.inDays == _daysForYesterday) {
    return kTimeAgoStrings.yesterday;
  }

  return daysAgoFor(elapsed.inDays);
}
