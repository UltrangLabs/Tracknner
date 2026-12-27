// Daily mission card constants
const kDailyMissionCardDimensions = (
  cardPadding: 14.0,
  iconPadding: 10.0,
  iconSize: 24.0,
  checkIconSize: 26.0,
  shadowBlurRadius: 10.0,
  shadowOffsetY: 4.0,
);

// Daily mission card copy
const kDailyMissionStrings = (
  dailyMissionTag: 'MISIÓN DIARIA',
  completedMissionTag: 'MISIÓN CUMPLIDA',
);

String missionTitleFor(int targetDurationSeconds) {
  return 'Objetivo de hoy: Corre ${targetDurationSeconds ~/ 60} minutos';
}
