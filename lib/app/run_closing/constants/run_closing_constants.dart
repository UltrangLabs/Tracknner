import 'package:flutter/widgets.dart';

enum RunClosingKeys implements LocalKey {
  loading,
  error,
  retryButton,
  exitButton,
}

const kRunClosingStrings = (
  loading: 'Calculando tus monedas…',
  retryLabel: 'Reintentar',
  exitLabel: 'Volver al inicio',
);
