const kRoutesPath = (
  dashboard: '/',
  inicio: '/',
  carrera: '/carrera',
  carreraSesion: '/carrera/sesion',
  resumen: '/resumen',
  resumenSinCarreras: '/resumen/sin-carreras',
  resumenHoy: '/resumen/hoy',
  historia: '/historia',
  mascota: '/mascota',
);

// Parámetro y ruta concreta del detalle de una carrera
const String kRunDetailParam = 'sessionId';

String runDetailPathFor(String sessionId) =>
    '${kRoutesPath.historia}/$sessionId';

// Resumen de una carrera dentro de «Tu día»: la cierra si hace falta.
String runSummaryPathFor(String sessionId) =>
    '${kRoutesPath.resumenHoy}/$sessionId';
