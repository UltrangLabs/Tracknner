import 'package:flutter/material.dart';

const Color primaryColor = Color.fromRGBO(241, 146, 2, 1);
const Color secondaryColor = Color.fromRGBO(255, 247, 200, 1);
const Color tertiaryColor = Color.fromRGBO(218, 154, 60, 1);
const Color quaternaryColor = Color.fromRGBO(253, 254, 247, 1);
const Color quinaryColor = Color.fromRGBO(254, 223, 165, 1);
const Color sextarianColor = Color.fromRGBO(241, 190, 116, 1);
const Color septarianColor = Color.fromRGBO(226, 148, 31, 1);
const Color octarineColor = Color.fromRGBO(255, 252, 227, 1);

const List<Color> _colorThemes = [
  primaryColor,
  secondaryColor,
  tertiaryColor,
  quaternaryColor,
  quinaryColor,
  sextarianColor,
  septarianColor,
  octarineColor,
];

class AppTheme {
  final int selectedColor;

  AppTheme({this.selectedColor = 0})
    : assert(selectedColor >= 0 && selectedColor < _colorThemes.length);

  ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: _colorThemes[selectedColor],
    );
  }
}

// Navigation and UI colors
const Color navActiveColor = primaryColor;
const Color navInactiveColor = Color.fromRGBO(142, 142, 147, 1);
const Color navBackgroundColor = Color.fromRGBO(255, 255, 255, 1);
const Color navBorderColor = Color.fromRGBO(230, 232, 236, 1);
const Color transparentColor = Color.fromRGBO(0, 0, 0, 0);
const Color surfaceBackgroundColor = Color.fromRGBO(248, 249, 250, 1);
const Color textPrimaryColor = Color.fromRGBO(33, 33, 33, 1);
const Color textSecondaryColor = Color.fromRGBO(117, 117, 117, 1);

// Profile and Card UI monochromatic colors
const Color whiteColor = Color.fromRGBO(255, 255, 255, 1);
const Color progressBarBackgroundColor = Color.fromRGBO(240, 241, 244, 1);
const Color petHaloBackgroundColor = Color.fromRGBO(255, 252, 245, 1);
const Color petHaloBorderColor = Color.fromRGBO(248, 237, 216, 1);
const Color cardBackgroundColor = Color.fromRGBO(255, 255, 255, 1);
const Color cardShadowColor = Color.fromRGBO(0, 0, 0, 0.04);
const Color inputBorderColor = Color.fromRGBO(225, 228, 233, 1);
const Color inputErrorColor = Color.fromRGBO(210, 80, 60, 1);

// Botones de compra o alimentación sin monedas suficientes
const Color unaffordableButtonColor = Color.fromRGBO(242, 236, 226, 1);
const Color unaffordableContentColor = Color.fromRGBO(158, 150, 138, 1);

// Run session controls
const Color runControlColor = Color.fromRGBO(24, 32, 43, 1);
