import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../domain/entities/run_reward_breakdown.dart';
import '../constants/rewards_constants.dart';
import '../constants/rewards_keys.dart';
import 'summary_card_style.dart';

/// Monedas de la carrera: tiempo, misión, bonos (si hay) y total acreditado.
class RewardBreakdownCard extends StatelessWidget {
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    color: textPrimaryColor,
  );

  final RunRewardBreakdown breakdown;

  const RewardBreakdownCard({super.key, required this.breakdown});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: kSummaryCardPadding,
      decoration: kSummaryCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kRunSummaryStrings.coinsTitle, style: _titleStyle),
          SizedBox(height: kRunSummaryDimensions.rowSpacing),
          _CoinsRow(
            key: RewardsKeys.timeCoins,
            label: kRunSummaryStrings.timeCoinsLabel,
            coins: breakdown.timeCoins,
          ),
          SizedBox(height: kRunSummaryDimensions.rowSpacing),
          _CoinsRow(
            key: RewardsKeys.missionCoins,
            label: kRunSummaryStrings.missionCoinsLabel,
            coins: breakdown.missionCoins,
          ),
          if (breakdown.bonusCoins > 0) ...[
            SizedBox(height: kRunSummaryDimensions.rowSpacing),
            _CoinsRow(
              key: RewardsKeys.bonusCoins,
              label: kRunSummaryStrings.bonusCoinsLabel,
              coins: breakdown.bonusCoins,
            ),
          ],
          Divider(
            height: kRunSummaryDimensions.dividerHeight,
            color: navBorderColor,
          ),
          _CoinsRow(
            key: RewardsKeys.totalCoins,
            label: kRunSummaryStrings.totalCoinsLabel,
            coins: breakdown.grantedCoins,
            isTotal: true,
          ),
          if (breakdown.reachedDailyCap) ...[
            SizedBox(height: kRunSummaryDimensions.rowSpacing),
            const _DailyCapNotice(key: RewardsKeys.dailyCapNotice),
          ],
        ],
      ),
    );
  }
}

class _CoinsRow extends StatelessWidget {
  final String label;
  final int coins;
  final bool isTotal;

  const _CoinsRow({
    super.key,
    required this.label,
    required this.coins,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: isTotal ? kSummaryValueStyle : kSummaryLabelStyle,
          ),
        ),
        Icon(
          Icons.monetization_on_rounded,
          size: kRunSummaryDimensions.noticeIconSize,
          color: primaryColor,
        ),
        SizedBox(width: kAppSpacing.spacingMicro),
        Text(
          earnedCoinsFor(coins),
          style: isTotal ? kSummaryTotalStyle : kSummaryValueStyle,
        ),
      ],
    );
  }
}

class _DailyCapNotice extends StatelessWidget {
  static final BoxDecoration _decoration = BoxDecoration(
    color: secondaryColor,
    borderRadius: BorderRadius.all(
      Radius.circular(kRunSummaryDimensions.noticeRadius),
    ),
  );

  const _DailyCapNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(kAppSpacing.spacingGap),
      decoration: _decoration,
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: kRunSummaryDimensions.noticeIconSize,
            color: septarianColor,
          ),
          SizedBox(width: kAppSpacing.spacingTiny),
          Expanded(
            child: Text(
              kRunSummaryStrings.dailyCapNotice,
              style: kSummaryLabelStyle,
            ),
          ),
        ],
      ),
    );
  }
}
