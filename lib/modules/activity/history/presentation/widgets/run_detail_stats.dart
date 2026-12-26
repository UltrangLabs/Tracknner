import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../domain/entities/run_record.dart';
import '../constants/history_constants.dart';
import 'coming_soon_badge.dart';
import 'history_card_style.dart';

/// Pausa, monedas, distancia y ritmo; distancia y ritmo muestran
/// «Próximamente» hasta que exista el GPS (#37).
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
            _StatTile.comingSoon(
              icon: Icons.straighten_rounded,
              label: kHistoryStrings.distanceLabel,
            ),
            SizedBox(width: gap),
            _StatTile.comingSoon(
              icon: Icons.speed_rounded,
              label: kHistoryStrings.paceLabel,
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
  final String? value;

  const _StatTile({
    required this.icon,
    required this.label,
    required String this.value,
  });

  const _StatTile.comingSoon({required this.icon, required this.label})
    : value = null;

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
            _valueOrComingSoon(),
          ],
        ),
      ),
    );
  }

  Widget _valueOrComingSoon() {
    final String? value = this.value;

    return value == null
        ? const ComingSoonBadge()
        : Text(value, style: kHistoryValueStyle);
  }
}
