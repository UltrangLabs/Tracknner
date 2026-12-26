import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../domain/entities/run_record.dart';
import '../constants/history_constants.dart';
import 'history_card_style.dart';

/// Pausa, monedas, distancia y ritmo; distancia y ritmo muestran «—» hasta
/// que exista el GPS (#37).
class RunDetailStats extends StatelessWidget {
  final RunRecord run;

  const RunDetailStats({super.key, required this.run});

  @override
  Widget build(BuildContext context) {
    final double gap = kAppSpacing.spacingGap;

    return Column(
      children: [
        Row(
          children: [
            _StatTile(
              icon: Icons.pause_circle_rounded,
              label: kHistoryStrings.pausedLabel,
              value: formatElapsed(run.pausedDuration),
            ),
            SizedBox(width: gap),
            _StatTile(
              icon: Icons.monetization_on_rounded,
              label: kHistoryStrings.coinsLabel,
              value: coinsValueFor(run.earnedCoins),
            ),
          ],
        ),
        SizedBox(height: gap),
        Row(
          children: [
            _StatTile(
              icon: Icons.straighten_rounded,
              label: kHistoryStrings.distanceLabel,
              value: kHistoryStrings.noGpsValue,
            ),
            SizedBox(width: gap),
            _StatTile(
              icon: Icons.speed_rounded,
              label: kHistoryStrings.paceLabel,
              value: kHistoryStrings.noGpsValue,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: kHistoryCardPadding,
        decoration: kHistoryCardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: kHistoryDimensions.statIconSize,
              color: primaryColor,
            ),
            SizedBox(height: kAppSpacing.spacingTiny),
            Text(label, style: kHistoryLabelStyle),
            SizedBox(height: kAppSpacing.spacingMicro),
            Text(value, style: kHistoryValueStyle),
          ],
        ),
      ),
    );
  }
}
