const kRoutesPath = (
  dashboard: '/',
  inicio: '/',
  carrera: '/carrera',
  carreraSesion: '/carrera/sesion',
  resumen: '/resumen',
  historia: '/historia',
  mascota: '/mascota',
);

// Parámetro y ruta concreta del detalle de una carrera
const String kRunDetailParam = 'sessionId';

String runDetailPathFor(String sessionId) =>
    '${kRoutesPath.historia}/$sessionId';
