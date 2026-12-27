import '../../../core/di/injection_container.dart';
import '../../../modules/activity/activity_module.dart';
import '../constants/routes_path_constant.dart';

typedef HasRunsToday = Future<bool> Function();

final Set<String> _pagesToChoose = {
  kRoutesPath.resumen,
  kRoutesPath.resumenHoy,
  kRoutesPath.resumenSinCarreras,
};

/// Si hoy ya hay carreras, según el día local. Si la consulta falla responde
/// `false`, y «Resumen» invita a correr.
Future<bool> hasRunsToday() async {
  final TodayRunsController controller = sl<TodayRunsController>();

  try {
    await controller.load();
    return controller.data?.isNotEmpty ?? false;
  } finally {
    controller.dispose();
  }
}

/// Elige la página de «Resumen»: «Tu día» si hoy hay carreras y «Aún no
/// corres hoy» si no. El resumen de una carrera (`/resumen/hoy/<id>`) no se
/// redirige.
Future<String?> resumenRedirectFor(
  String path, {
  HasRunsToday hasRuns = hasRunsToday,
}) async {
  if (!_pagesToChoose.contains(path)) {
    return null;
  }

  final String page = await hasRuns()
      ? kRoutesPath.resumenHoy
      : kRoutesPath.resumenSinCarreras;

  return page == path ? null : page;
}
