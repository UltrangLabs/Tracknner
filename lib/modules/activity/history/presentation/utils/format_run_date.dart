import '../constants/history_constants.dart';

const int _digitsPerUnit = 2;

/// «Lunes 14 de diciembre». Usa la fecha tal como llega: quien la muestra la
/// pasa a hora local.
String formatRunDate(DateTime date) {
  final String weekday = kWeekdayNames[date.weekday - DateTime.monday];
  final String month = kMonthNames[date.month - DateTime.january];

  return '$weekday ${date.day} de $month';
}

/// «07:00 – 07:30».
String formatRunTimeRange({required DateTime start, required DateTime end}) {
  return '${_formatClock(start)} – ${_formatClock(end)}';
}

String _formatClock(DateTime time) {
  final String hours = time.hour.toString().padLeft(_digitsPerUnit, '0');
  final String minutes = time.minute.toString().padLeft(_digitsPerUnit, '0');

  return '$hours:$minutes';
}
