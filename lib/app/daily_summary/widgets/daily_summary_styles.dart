import 'package:flutter/material.dart';

import '../../../shared/theme/app_theme.dart';
import '../constants/daily_summary_constants.dart';

final BoxDecoration kDailySummaryCardDecoration = BoxDecoration(
  color: cardBackgroundColor,
  borderRadius: BorderRadius.all(
    Radius.circular(kDailySummaryDimensions.cardRadius),
  ),
  border: Border.fromBorderSide(
    BorderSide(
      color: navBorderColor,
      width: kDailySummaryDimensions.cardBorderWidth,
    ),
  ),
  boxShadow: [
    BoxShadow(
      color: cardShadowColor,
      blurRadius: kDailySummaryDimensions.cardShadowBlurRadius,
      offset: Offset(0, kDailySummaryDimensions.cardShadowOffsetY),
    ),
  ],
);

final TextStyle kDailySummaryTitleStyle = TextStyle(
  fontSize: kDailySummaryDimensions.titleFontSize,
  fontWeight: FontWeight.w800,
  color: textPrimaryColor,
);

final TextStyle kDailySummarySectionStyle = TextStyle(
  fontSize: kDailySummaryDimensions.sectionFontSize,
  fontWeight: FontWeight.w700,
  color: textPrimaryColor,
);

final TextStyle kDailySummaryBodyStyle = TextStyle(
  fontSize: kDailySummaryDimensions.bodyFontSize,
  color: textSecondaryColor,
);
