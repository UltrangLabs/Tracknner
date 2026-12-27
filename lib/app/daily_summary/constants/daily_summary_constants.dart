import 'package:flutter/widgets.dart';

enum DailySummaryKeys implements LocalKey {
  noRunsScreen,
  todayScreen,
  todayCoins,
  todayRunsList,
  startRunButton,
}

const kNoRunsTodayStrings = (
  title: 'Aún no corres hoy',
  subtitle: 'Sal a correr con tu mascota y cumple la misión de hoy.',
  startRunLabel: 'Empezar carrera',
);

const kTodaySummaryStrings = (
  title: 'Tu día',
  coinsLabel: 'Monedas de hoy',
  runsTitle: 'Carreras de hoy',
);

String todayCoinsFor(int earnedCoins, int dailyCoinsCap) =>
    '$earnedCoins / $dailyCoinsCap';

const kDailySummaryDimensions = (
  cardRadius: 16.0,
  cardBorderWidth: 1.0,
  cardShadowBlurRadius: 12.0,
  cardShadowOffsetY: 4.0,
  coinIconSize: 28.0,
  coinsFontSize: 28.0,
  titleFontSize: 24.0,
  sectionFontSize: 15.0,
  bodyFontSize: 14.0,
);
