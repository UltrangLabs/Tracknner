import 'package:flutter/material.dart';

import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../constants/daily_summary_constants.dart';
import 'daily_summary_styles.dart';

/// Las monedas ganadas hoy frente al tope diario.
class TodayCoinsCard extends StatelessWidget {
  final int earnedCoins;
  final int dailyCoinsCap;

  const TodayCoinsCard({
    super.key,
    required this.earnedCoins,
    required this.dailyCoinsCap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(kAppSpacing.spacingCompact),
      decoration: kDailySummaryCardDecoration,
      child: Row(
        children: [
          Icon(
            Icons.monetization_on_rounded,
            color: primaryColor,
            size: kDailySummaryDimensions.coinIconSize,
          ),
          SizedBox(width: kAppSpacing.spacingGap),
          Expanded(
            child: Text(
              kTodaySummaryStrings.coinsLabel,
              style: kDailySummaryBodyStyle,
            ),
          ),
          Text(
            todayCoinsFor(earnedCoins, dailyCoinsCap),
            key: DailySummaryKeys.todayCoins,
            style: TextStyle(
              fontSize: kDailySummaryDimensions.coinsFontSize,
              fontWeight: FontWeight.w800,
              color: textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
