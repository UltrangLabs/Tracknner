import 'package:flutter/widgets.dart';

/// Momento de la carrera que el compañero refleja. `activity` no sabe quién
/// es el compañero: `app/` decide qué dibujar en cada estado.
enum RunCompanionState { ready, running, paused, finished }

typedef RunCompanionBuilder = Widget Function(
  BuildContext context,
  RunCompanionState state,
);
