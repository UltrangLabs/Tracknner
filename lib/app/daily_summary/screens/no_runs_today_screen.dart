import 'package:flutter/material.dart';

import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../../daily_mission/widgets/today_mission_card.dart';
import '../constants/daily_summary_constants.dart';
import '../widgets/daily_summary_styles.dart';

/// «Resumen» cuando hoy todavía no hay carreras: la misión de hoy y un
/// botón para empezar.
class NoRunsTodayScreen extends StatelessWidget {
  final VoidCallback onStartRun;
  final Listenable? refreshSignal;
  final Widget? missionCard;

  const NoRunsTodayScreen({
    super.key,
    required this.onStartRun,
    this.refreshSignal,
    this.missionCard,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: DailySummaryKeys.noRunsScreen,
      backgroundColor: surfaceBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(kAppSpacing.spacingDefault),
          children: [
            Text(kNoRunsTodayStrings.title, style: kDailySummaryTitleStyle),
            SizedBox(height: kAppSpacing.spacingTiny),
            Text(kNoRunsTodayStrings.subtitle, style: kDailySummaryBodyStyle),
            SizedBox(height: kAppSpacing.spacingMedium),
            missionCard ?? TodayMissionCard(refreshSignal: refreshSignal),
            SizedBox(height: kAppSpacing.spacingMedium),
            FilledButton(
              key: DailySummaryKeys.startRunButton,
              onPressed: onStartRun,
              style: FilledButton.styleFrom(backgroundColor: primaryColor),
              child: Text(kNoRunsTodayStrings.startRunLabel),
            ),
          ],
        ),
      ),
    );
  }
}
