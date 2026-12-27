import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/domain/types/app_uuid.dart';
import '../../../modules/activity/activity_module.dart';
import '../../../modules/gamification/gamification_module.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/reload_on_signal.dart';
import '../../daily_mission/widgets/today_mission_card.dart';
import '../constants/daily_summary_constants.dart';
import '../widgets/daily_summary_styles.dart';
import '../widgets/today_coins_card.dart';

/// «Tu día»: monedas de hoy, la misión de hoy y las carreras del día. Tocar
/// una carrera abre su resumen.
class TodaySummaryScreen extends StatelessWidget {
  final ValueChanged<AppUuid> onOpenRun;
  final Listenable? refreshSignal;
  final RunPetBuilder? petBuilder;
  final Widget? missionCard;
  final TodayRunsController Function()? controllerFactory;

  const TodaySummaryScreen({
    super.key,
    required this.onOpenRun,
    this.refreshSignal,
    this.petBuilder,
    this.missionCard,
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
          child: Scaffold(
            key: DailySummaryKeys.todayScreen,
            backgroundColor: surfaceBackgroundColor,
            body: SafeArea(
              child: _TodaySummaryBody(
                onOpenRun: onOpenRun,
                petBuilder: petBuilder,
                missionCard:
                    missionCard ??
                    TodayMissionCard(refreshSignal: refreshSignal),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TodaySummaryBody extends StatelessWidget {
  final ValueChanged<AppUuid> onOpenRun;
  final RunPetBuilder? petBuilder;
  final Widget missionCard;

  const _TodaySummaryBody({
    required this.onOpenRun,
    required this.petBuilder,
    required this.missionCard,
  });

  @override
  Widget build(BuildContext context) {
    final List<RunRecord> runs =
        context.watch<TodayRunsController>().data ?? const [];
    final int earnedCoins = runs.fold(
      0,
      (total, run) => total + run.earnedCoins,
    );

    return ListView(
      key: DailySummaryKeys.todayRunsList,
      padding: EdgeInsets.all(kAppSpacing.spacingDefault),
      children: [
        Text(kTodaySummaryStrings.title, style: kDailySummaryTitleStyle),
        SizedBox(height: kAppSpacing.spacingCompact),
        TodayCoinsCard(
          earnedCoins: earnedCoins,
          dailyCoinsCap: kRunRewardRules.dailyCoinsCap,
        ),
        SizedBox(height: kAppSpacing.spacingCompact),
        missionCard,
        SizedBox(height: kAppSpacing.spacingMedium),
        Text(kTodaySummaryStrings.runsTitle, style: kDailySummarySectionStyle),
        SizedBox(height: kAppSpacing.spacingGap),
        for (final RunRecord run in runs) ...[
          RunHistoryCard(
            key: ValueKey<String>(run.id.value),
            run: run,
            petBuilder: petBuilder,
            onTap: () => onOpenRun(run.id),
          ),
          SizedBox(height: kAppSpacing.spacingGap),
        ],
      ],
    );
  }
}
