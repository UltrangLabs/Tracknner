// History screen copy
const kHistoryStrings = (
  title: 'Historial',
  emptyTitle: 'Aún no tienes carreras',
  emptyBody: 'Cuando termines una carrera, aparecerá aquí.',
  retryLabel: 'Reintentar',
  backLabel: 'Volver',
  detailTitle: 'Detalle de la carrera',
  activeTimeLabel: 'TIEMPO ACTIVO',
  pausedLabel: 'Pausa',
  coinsLabel: 'Monedas',
  distanceLabel: 'Distancia',
  paceLabel: 'Ritmo',
  noGpsValue: '—',
  mapPlaceholder: 'El mapa estará disponible con GPS',
  comingSoon: 'Próximamente',
);

String coinsValueFor(int coins) => '+$coins';

String lastRunLineFor({required String elapsed, required String timeAgo}) =>
    'Última carrera: $elapsed · $timeAgo';

// Relative time
const kTimeAgoStrings = (justNow: 'hace un momento', yesterday: 'ayer');

String minutesAgoFor(int minutes) => 'hace $minutes min';

String hoursAgoFor(int hours) => 'hace $hours h';

String daysAgoFor(int days) => 'hace $days días';

// Dates in Spanish, indexed by DateTime.weekday - 1 and DateTime.month - 1
const List<String> kWeekdayNames = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const List<String> kMonthNames = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

// History screen dimensions
const kHistoryDimensions = (
  cardPadding: 16.0,
  cardRadius: 16.0,
  cardShadowBlurRadius: 12.0,
  cardShadowOffsetY: 4.0,
  cardBorderWidth: 1.0,
  cardElapsedFontSize: 28.0,
  detailElapsedFontSize: 56.0,
  elapsedLetterSpacing: -1.0,
  labelLetterSpacing: 1.2,
  statIconSize: 20.0,
  emptyIconSize: 56.0,
  mapHeight: 180.0,
  mapIconSize: 40.0,
  lastRunIconSize: 18.0,
  badgeHorizontalPadding: 10.0,
  badgeVerticalPadding: 4.0,
  badgeRadius: 999.0,
  badgeFontSize: 12.0,
);

// Screen layout
const kHistoryLayout = (
  titleFontSize: 26.0,
  listSpacing: 12.0,
  detailSectionSpacing: 20.0,
);
