// Run summary copy
const kRunSummaryStrings = (
  title: '¡Carrera terminada!',
  activeTimeLabel: 'TIEMPO ACTIVO',
  coinsTitle: 'Monedas ganadas',
  timeCoinsLabel: 'Tiempo',
  missionCoinsLabel: 'Misión del día',
  bonusCoinsLabel: 'Bonos',
  totalCoinsLabel: 'Total',
  dailyCapNotice: 'Llegaste al tope de 350 monedas de hoy',
  missionAccomplished: '¡Misión cumplida!',
  missionAlreadyCompleted: 'Ya cumpliste la misión de hoy',
  exitLabel: 'Volver al inicio',
);

String earnedCoinsFor(int coins) => '+$coins';

String missingMinutesFor(int minutes) {
  return 'Te faltaron $minutes min para la misión de hoy';
}

// Run summary dimensions
const kRunSummaryDimensions = (
  cardPadding: 16.0,
  cardRadius: 16.0,
  cardBorderWidth: 1.0,
  cardShadowBlurRadius: 10.0,
  cardShadowOffsetY: 4.0,
  rowSpacing: 10.0,
  dividerHeight: 20.0,
  outcomeIconSize: 26.0,
  noticeIconSize: 18.0,
  noticeRadius: 12.0,
  activeTimeFontSize: 48.0,
  titleFontSize: 24.0,
);
