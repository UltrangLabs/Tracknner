import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../../missions/domain/entities/daily_mission.dart';
import '../../domain/entities/run_reward.dart';
import '../constants/rewards_constants.dart';
import '../constants/rewards_keys.dart';
import '../utils/mission_outcome.dart';
import '../widgets/mission_outcome_card.dart';
import '../widgets/reward_breakdown_card.dart';

/// Resumen al terminar una carrera: tiempo, monedas y misión del día.
///
/// Solo muestra lo que le pasa `app/`; [onExit] decide a dónde lleva el botón,
/// y [onBack] a dónde lleva el botón atrás del sistema (sin él, hace lo mismo
/// que el botón).
class RunSummaryScreen extends StatelessWidget {
  final RunReward reward;
  final Duration activeDuration;
  final DailyMission mission;
  final VoidCallback onExit;
  final VoidCallback? onBack;
  final Widget? companion;

  const RunSummaryScreen({
    super.key,
    required this.reward,
    required this.activeDuration,
    required this.mission,
    required this.onExit,
    this.onBack,
    this.companion,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          (onBack ?? onExit)();
        }
      },
      child: Scaffold(
        key: RewardsKeys.summaryScreen,
        backgroundColor: surfaceBackgroundColor,
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(kAppSpacing.spacingDefault),
            children: [
              Text(
                kRunSummaryStrings.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: kRunSummaryDimensions.titleFontSize,
                  fontWeight: FontWeight.w800,
                  color: textPrimaryColor,
                ),
              ),
              SizedBox(height: kAppSpacing.spacingCompact),
              if (companion case final Widget companion) ...[
                companion,
                SizedBox(height: kAppSpacing.spacingCompact),
              ],
              Text(
                kRunSummaryStrings.activeTimeLabel,
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: textSecondaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                formatElapsed(activeDuration),
                key: RewardsKeys.activeTime,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: kRunSummaryDimensions.activeTimeFontSize,
                  fontWeight: FontWeight.w800,
                  color: primaryColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              SizedBox(height: kAppSpacing.spacingMedium),
              RewardBreakdownCard(breakdown: reward.breakdown),
              SizedBox(height: kAppSpacing.spacingCompact),
              MissionOutcomeCard(
                key: RewardsKeys.missionOutcome,
                outcome: missionOutcomeFor(
                  reward: reward,
                  mission: mission,
                  activeDuration: activeDuration,
                ),
              ),
              SizedBox(height: kAppSpacing.spacingLarge),
              FilledButton(
                key: RewardsKeys.exitButton,
                onPressed: onExit,
                style: FilledButton.styleFrom(backgroundColor: primaryColor),
                child: Text(kRunSummaryStrings.exitLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
