import 'package:flutter/material.dart';

import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../constants/home_constants.dart';
import '../constants/home_keys.dart';

/// Nota pequeña que avisa que la app está en versión beta.
class BetaNotice extends StatelessWidget {
  static final BoxDecoration _decoration = BoxDecoration(
    color: secondaryColor,
    borderRadius: BorderRadius.all(
      Radius.circular(kBetaNoticeDimensions.radius),
    ),
    border: Border.fromBorderSide(
      BorderSide(color: quinaryColor, width: kBetaNoticeDimensions.borderWidth),
    ),
  );

  static const TextStyle _titleStyle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w700,
    color: septarianColor,
  );

  static const TextStyle _messageStyle = TextStyle(
    fontSize: 12.0,
    color: textSecondaryColor,
  );

  const BetaNotice({super.key = HomeKeys.betaNotice});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: kAppSpacing.spacingGap,
        vertical: kAppSpacing.spacingTiny,
      ),
      decoration: _decoration,
      child: Row(
        children: [
          Icon(
            Icons.science_outlined,
            color: septarianColor,
            size: kBetaNoticeDimensions.iconSize,
          ),
          SizedBox(width: kAppSpacing.spacingTiny),
          Text(kHomeStrings.betaNoticeTitle, style: _titleStyle),
          SizedBox(width: kAppSpacing.spacingTiny),
          Expanded(
            child: Text(kHomeStrings.betaNoticeMessage, style: _messageStyle),
          ),
        ],
      ),
    );
  }
}
