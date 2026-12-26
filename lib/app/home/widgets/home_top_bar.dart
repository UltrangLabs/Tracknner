import 'package:flutter/material.dart';

import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../constants/home_constants.dart';

/// Barra superior del inicio: logo de la app y un espacio a la derecha
/// ([trailing]) que llena otro módulo, p. ej. el saldo de `profile/wallet`.
class HomeTopBar extends StatelessWidget {
  static final double _logoSize = kHomeTopBarDimensions.logoSize;
  static final double _iconSize = kHomeTopBarDimensions.logoIconSize;

  static final BorderRadius _logoRadius = BorderRadius.all(
    Radius.circular(kHomeTopBarDimensions.logoRadius),
  );

  static const TextStyle _logoTextStyle = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );

  static final BoxDecoration _logoDecoration = BoxDecoration(
    color: primaryColor,
    borderRadius: _logoRadius,
  );

  final Widget trailing;

  const HomeTopBar({super.key, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: _logoSize,
              height: _logoSize,
              decoration: _logoDecoration,
              child: Center(
                child: ClipRRect(
                  borderRadius: _logoRadius,
                  child: Image.asset(
                    kHomeStrings.appLogoPath,
                    width: _iconSize,
                    height: _iconSize,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            SizedBox(width: kAppSpacing.spacingGap),
            Text(kHomeStrings.appName, style: _logoTextStyle),
          ],
        ),
        trailing,
      ],
    );
  }
}
