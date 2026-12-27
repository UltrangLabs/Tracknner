import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../../../../shared/widgets/reload_on_signal.dart';
import '../../domain/entities/run_record.dart';
import '../constants/history_constants.dart';
import '../constants/history_keys.dart';
import '../controllers/today_runs_controller.dart';
import '../utils/format_run_date.dart';
import 'history_card_style.dart';

typedef TodayRunsControllerFactory = TodayRunsController Function();

/// Las carreras de hoy, en pequeño, para la pestaña «Carrera». No muestra
/// nada si hoy no hay carreras. [refreshSignal] avisa cuando termina una
/// carrera, para volver a cargar.
class TodayRunsSummary extends StatelessWidget {
  final Listenable? refreshSignal;
  final TodayRunsControllerFactory? controllerFactory;

  const TodayRunsSummary({
    super.key,
    this.refreshSignal,
    this.controllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TodayRunsController>(
      create: (_) {
        final TodayRunsController controller =
            controllerFactory?.call() ?? sl<TodayRunsController>();
        Future<void>.microtask(controller.load);
        return controller;
      },
      child: Builder(
        builder: (context) => ReloadOnSignal(
          signal: refreshSignal,
          onSignal: context.read<TodayRunsController>().load,
          child: const _TodayRunsCard(),
        ),
      ),
    );
  }
}

class _TodayRunsCard extends StatelessWidget {
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w700,
    color: textPrimaryColor,
  );

  const _TodayRunsCard();

  @override
  Widget build(BuildContext context) {
    final TodayRunsController controller = context.watch<TodayRunsController>();
    final List<RunRecord> runs = controller.data ?? const [];

    if (runs.isEmpty) {
      return const SizedBox.shrink();
    }

    final int hiddenRuns = runs.length - kTodayRunsVisibleLimit;

    return Container(
      key: HistoryKeys.todayRunsSummary,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: kAppSpacing.spacingWideGap,
        vertical: kAppSpacing.spacingGap,
      ),
      decoration: kHistoryCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.today_rounded,
                size: kHistoryDimensions.todayIconSize,
                color: primaryColor,
              ),
              SizedBox(width: kAppSpacing.spacingInline),
              Text(kTodayRunsStrings.title, style: _titleStyle),
              const Spacer(),
              Text(
                todayTotalFor(formatElapsed(controller.totalActiveDuration)),
                style: kHistoryLabelStyle,
              ),
            ],
          ),
          for (final RunRecord run in runs.take(kTodayRunsVisibleLimit)) ...[
            SizedBox(height: kHistoryDimensions.todayRowSpacing),
            _TodayRunRow(run: run),
          ],
          if (hiddenRuns > 0) ...[
            SizedBox(height: kHistoryDimensions.todayRowSpacing),
            Text(moreTodayRunsFor(hiddenRuns), style: kHistoryLabelStyle),
          ],
        ],
      ),
    );
  }
}

class _TodayRunRow extends StatelessWidget {
  static const TextStyle _elapsedStyle = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w700,
    color: textPrimaryColor,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  final RunRecord run;

  const _TodayRunRow({required this.run});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          formatRunTimeRange(
            start: run.startedAt.toLocal(),
            end: run.endedAt.toLocal(),
          ),
          style: kHistoryLabelStyle,
        ),
        const Spacer(),
        Text(formatElapsed(run.activeDuration), style: _elapsedStyle),
      ],
    );
  }
}
