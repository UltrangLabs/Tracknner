import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_theme.dart';
import '../constants/rewards_constants.dart';

/// Fondo de las tarjetas del resumen, igual al de la misión del día.
final BoxDecoration kSummaryCardDecoration = BoxDecoration(
  color: cardBackgroundColor,
  borderRadius: BorderRadius.all(
    Radius.circular(kRunSummaryDimensions.cardRadius),
  ),
  border: Border.fromBorderSide(
    BorderSide(
      color: navBorderColor,
      width: kRunSummaryDimensions.cardBorderWidth,
    ),
  ),
  boxShadow: [
    BoxShadow(
      color: cardShadowColor,
      blurRadius: kRunSummaryDimensions.cardShadowBlurRadius,
      offset: Offset(0, kRunSummaryDimensions.cardShadowOffsetY),
    ),
  ],
);

final EdgeInsets kSummaryCardPadding = EdgeInsets.all(
  kRunSummaryDimensions.cardPadding,
);

const TextStyle kSummaryLabelStyle = TextStyle(
  fontSize: 14.0,
  fontWeight: FontWeight.w500,
  color: textSecondaryColor,
);

const TextStyle kSummaryValueStyle = TextStyle(
  fontSize: 15.0,
  fontWeight: FontWeight.w700,
  color: textPrimaryColor,
);

const TextStyle kSummaryTotalStyle = TextStyle(
  fontSize: 18.0,
  fontWeight: FontWeight.w800,
  color: primaryColor,
);
