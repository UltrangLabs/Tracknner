import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/injection_container.dart';
import '../../../modules/gamification/gamification_module.dart';
import '../../../shared/widgets/reload_on_signal.dart';
import '../controllers/today_mission_controller.dart';

enum TodayMissionKeys implements LocalKey { card }

/// La misión de hoy, cumplida o pendiente. Vuelve a cargar cuando
/// [refreshSignal] avisa (al cerrar una carrera). Sin misión no muestra nada.
class TodayMissionCard extends StatelessWidget {
  final Listenable? refreshSignal;
  final TodayMissionController Function()? controllerFactory;

  const TodayMissionCard({
    super.key,
    this.refreshSignal,
    this.controllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TodayMissionController>(
      create: (_) {
        final TodayMissionController controller =
            controllerFactory?.call() ?? sl<TodayMissionController>();
        Future<void>.microtask(controller.load);
        return controller;
      },
      child: Builder(
        builder: (context) => ReloadOnSignal(
          signal: refreshSignal,
          onSignal: context.read<TodayMissionController>().load,
          child: const _TodayMissionBody(),
        ),
      ),
    );
  }
}

class _TodayMissionBody extends StatelessWidget {
  const _TodayMissionBody();

  @override
  Widget build(BuildContext context) {
    final DailyMission? mission = context.watch<TodayMissionController>().data;

    if (mission == null) {
      return const SizedBox.shrink();
    }

    return DailyMissionCard(
      key: TodayMissionKeys.card,
      targetDurationSeconds: switch (mission.goal) {
        ActiveTimeGoal(:final targetDuration) => targetDuration.inSeconds,
      },
      isCompleted: mission.isCompleted,
    );
  }
}
