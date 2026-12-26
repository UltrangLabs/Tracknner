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
