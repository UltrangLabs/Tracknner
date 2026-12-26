import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/history_constants.dart';
import '../constants/history_keys.dart';
import 'history_card_style.dart';

/// Lugar del mapa del recorrido; #37 lo reemplaza cuando exista el GPS.
class RunMapPlaceholder extends StatelessWidget {
  const RunMapPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: HistoryKeys.mapPlaceholder,
      height: kHistoryDimensions.mapHeight,
      width: double.infinity,
      decoration: kHistoryCardDecoration.copyWith(color: octarineColor),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.map_rounded,
            size: kHistoryDimensions.mapIconSize,
            color: sextarianColor,
          ),
          SizedBox(height: kAppSpacing.spacingTiny),
          Text(kHistoryStrings.mapPlaceholder, style: kHistoryLabelStyle),
        ],
      ),
    );
  }
}
