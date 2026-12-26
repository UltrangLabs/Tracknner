/// Datos de pausar, reanudar y finalizar una carrera.
abstract interface class RunSessionActionDto {
  static const String tappedAtKey = 'tappedAt';

  DateTime get tappedAt;
}
