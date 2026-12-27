const int _yearDigits = 4;
const int _monthAndDayDigits = 2;

/// Día local (`YYYY-MM-DD`) de [moment]: cuenta la medianoche del teléfono,
/// no la de UTC.
String localDateKeyFor(DateTime moment) {
  final DateTime local = moment.toLocal();
  final String year = local.year.toString().padLeft(_yearDigits, '0');
  final String month = local.month.toString().padLeft(_monthAndDayDigits, '0');
  final String day = local.day.toString().padLeft(_monthAndDayDigits, '0');

  return '$year-$month-$day';
}
