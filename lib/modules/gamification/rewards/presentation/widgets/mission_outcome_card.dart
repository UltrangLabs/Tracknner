import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/rewards_constants.dart';
import '../utils/mission_outcome.dart';
import 'summary_card_style.dart';

/// Qué pasó con la misión del día en esta carrera.
class MissionOutcomeCard extends StatelessWidget {
  final MissionOutcome outcome;

  const MissionOutcomeCard({super.key, required this.outcome});

  @override
  Widget build(BuildContext context) {
    final ({IconData icon, String message, String? coins}) content =
        switch (outcome) {
          MissionAccomplishedNow(:final rewardCoins) => (
            icon: Icons.check_circle_rounded,
            message: kRunSummaryStrings.missionAccomplished,
            coins: earnedCoinsFor(rewardCoins),
          ),
          MissionAlreadyCompleted() => (
            icon: Icons.check_circle_outline_rounded,
            message: kRunSummaryStrings.missionAlreadyCompleted,
            coins: null,
          ),
          MissionStillPending(:final missingMinutes) => (
            icon: Icons.flag_rounded,
            message: missingMinutesFor(missingMinutes),
            coins: null,
          ),
        };

    return Container(
      width: double.infinity,
      padding: kSummaryCardPadding,
      decoration: kSummaryCardDecoration,
      child: Row(
        children: [
          Icon(
            content.icon,
            size: kRunSummaryDimensions.outcomeIconSize,
            color: primaryColor,
          ),
          SizedBox(width: kAppSpacing.spacingGap),
          Expanded(child: Text(content.message, style: kSummaryValueStyle)),
          if (content.coins case final String coins)
            Text(coins, style: kSummaryTotalStyle),
        ],
      ),
    );
  }
}
