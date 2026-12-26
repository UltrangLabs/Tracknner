const int _digitsPerUnit = 2;

/// `MM:SS`, o `H:MM:SS` desde la primera hora. Descarta las milésimas.
String formatElapsed(Duration elapsed) {
  final int hours = elapsed.inHours;
  final String minutes = _twoDigits(
    elapsed.inMinutes.remainder(Duration.minutesPerHour),
  );
  final String seconds = _twoDigits(
    elapsed.inSeconds.remainder(Duration.secondsPerMinute),
  );

  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}

String _twoDigits(int value) => value.toString().padLeft(_digitsPerUnit, '0');
