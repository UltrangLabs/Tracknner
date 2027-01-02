/// Mensajes que ve el usuario cuando falla algo que no es una validación.
///
/// Explican qué pasó y qué puede hacer, sin detalles internos (SQL, tablas,
/// columnas, ids ni valores): el detalle técnico solo va al log de depuración.
const kUserErrorMessages = (
  unexpected: 'Ocurrió un problema inesperado. Inténtalo de nuevo.',
  storage: 'No pudimos guardar ni leer tus datos. Inténtalo de nuevo.',
  storageFull:
      'Tu teléfono no tiene espacio suficiente. Libera espacio e inténtalo '
      'de nuevo.',
);
