import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/wallet_constants.dart';

class CoinBalanceChip extends StatelessWidget {
  static final double _coinIconSize = kCoinBalanceChipDimensions.coinIconSize;

  static final EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: kCoinBalanceChipDimensions.horizontalPadding,
    vertical: kCoinBalanceChipDimensions.verticalPadding,
  );

  static final BoxDecoration _decoration = BoxDecoration(
    color: whiteColor,
    borderRadius: BorderRadius.all(
      Radius.circular(kCoinBalanceChipDimensions.radius),
    ),
    border: const Border.fromBorderSide(BorderSide(color: navBorderColor)),
  );

  static const TextStyle _coinTextStyle = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );

  final int coins;

  const CoinBalanceChip({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: _padding,
      decoration: _decoration,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.monetization_on_rounded,
            color: primaryColor,
            size: _coinIconSize,
          ),
          SizedBox(width: kAppSpacing.spacingInline),
          Text('$coins', style: _coinTextStyle),
        ],
      ),
    );
  }
}
