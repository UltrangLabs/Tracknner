import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_theme.dart';
import '../constants/history_constants.dart';

/// Fondo de las tarjetas del historial, igual al de la misión del día.
final BoxDecoration kHistoryCardDecoration = BoxDecoration(
  color: cardBackgroundColor,
  borderRadius: BorderRadius.all(
    Radius.circular(kHistoryDimensions.cardRadius),
  ),
  border: Border.fromBorderSide(
    BorderSide(
      color: navBorderColor,
      width: kHistoryDimensions.cardBorderWidth,
    ),
  ),
  boxShadow: [
    BoxShadow(
      color: cardShadowColor,
      blurRadius: kHistoryDimensions.cardShadowBlurRadius,
      offset: Offset(0, kHistoryDimensions.cardShadowOffsetY),
    ),
  ],
);

final EdgeInsets kHistoryCardPadding = EdgeInsets.all(
  kHistoryDimensions.cardPadding,
);

const TextStyle kHistoryLabelStyle = TextStyle(
  fontSize: 12.0,
  fontWeight: FontWeight.w600,
  color: textSecondaryColor,
);

const TextStyle kHistoryValueStyle = TextStyle(
  fontSize: 15.0,
  fontWeight: FontWeight.w700,
  color: textPrimaryColor,
);
