import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/history_constants.dart';
import '../constants/history_keys.dart';
import '../controllers/last_run_controller.dart';
import 'history_card_style.dart';
import 'reload_on_signal.dart';

typedef LastRunControllerFactory = LastRunController Function();

/// «Última carrera: 25:00 · hace 2 h». No muestra nada si aún no hay carreras.
/// [refreshSignal] avisa cuando termina una carrera, para volver a cargar.
class LastRunSummary extends StatelessWidget {
  final Listenable? refreshSignal;
  final LastRunControllerFactory? controllerFactory;

  const LastRunSummary({super.key, this.refreshSignal, this.controllerFactory});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LastRunController>(
      create: (_) {
        final controller = controllerFactory?.call() ?? sl<LastRunController>();
        Future<void>.microtask(controller.load);
        return controller;
      },
      child: Builder(
        builder: (context) => ReloadOnSignal(
          signal: refreshSignal,
          onSignal: context.read<LastRunController>().load,
          child: const _LastRunLine(),
        ),
      ),
    );
  }
}

class _LastRunLine extends StatelessWidget {
  const _LastRunLine();

  @override
  Widget build(BuildContext context) {
    final String? line = context.watch<LastRunController>().summaryLine;

    if (line == null) {
      return const SizedBox.shrink();
    }

    return Container(
      key: HistoryKeys.lastRunSummary,
      padding: kHistoryCardPadding,
      decoration: kHistoryCardDecoration,
      child: Row(
        children: [
          Icon(
            Icons.history_rounded,
            size: kHistoryDimensions.lastRunIconSize,
            color: primaryColor,
          ),
          SizedBox(width: kAppSpacing.spacingTiny),
          Expanded(child: Text(line, style: kHistoryValueStyle)),
        ],
      ),
    );
  }
}
