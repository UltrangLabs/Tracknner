import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/history_constants.dart';
import '../constants/history_keys.dart';
import 'history_card_style.dart';

class RunHistoryEmpty extends StatelessWidget {
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    color: textPrimaryColor,
  );

  const RunHistoryEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      key: HistoryKeys.historyEmpty,
      child: Padding(
        padding: EdgeInsets.all(kAppSpacing.spacingMedium),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.directions_run_rounded,
              size: kHistoryDimensions.emptyIconSize,
              color: sextarianColor,
            ),
            SizedBox(height: kAppSpacing.spacingCompact),
            Text(kHistoryStrings.emptyTitle, style: _titleStyle),
            SizedBox(height: kAppSpacing.spacingTiny),
            Text(
              kHistoryStrings.emptyBody,
              style: kHistoryLabelStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
