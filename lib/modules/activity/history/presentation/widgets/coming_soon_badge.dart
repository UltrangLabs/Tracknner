import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_theme.dart';
import '../constants/history_constants.dart';

/// «Próximamente», para lo que llega con el GPS (#37): distancia, ritmo y mapa.
class ComingSoonBadge extends StatelessWidget {
  static final TextStyle _textStyle = TextStyle(
    fontSize: kHistoryDimensions.badgeFontSize,
    fontWeight: FontWeight.w700,
    color: septarianColor,
  );

  const ComingSoonBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: kHistoryDimensions.badgeHorizontalPadding,
        vertical: kHistoryDimensions.badgeVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: secondaryColor,
        borderRadius: BorderRadius.all(
          Radius.circular(kHistoryDimensions.badgeRadius),
        ),
      ),
      child: Text(kHistoryStrings.comingSoon, style: _textStyle),
    );
  }
}
