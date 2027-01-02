import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_theme.dart';
import '../constants/pet_constants.dart';

/// Piezas compartidas por las tarjetas de la tienda de «Mascota».
final BoxDecoration kPetShopCardDecoration = BoxDecoration(
  color: cardBackgroundColor,
  borderRadius: BorderRadius.all(
    Radius.circular(kPetShopDimensions.cardRadius),
  ),
  border: Border.fromBorderSide(
    BorderSide(
      color: petHaloBorderColor,
      width: kPetShopDimensions.cardBorderWidth,
    ),
  ),
  boxShadow: [
    BoxShadow(
      color: cardShadowColor,
      blurRadius: kPetShopDimensions.cardShadowBlur,
      offset: Offset(0, kPetShopDimensions.cardShadowOffsetY),
    ),
  ],
);

/// Ícono del artículo dentro de un cuadro suave.
class PetShopItemIcon extends StatelessWidget {
  static final BoxDecoration _decoration = BoxDecoration(
    color: secondaryColor,
    borderRadius: BorderRadius.all(
      Radius.circular(kPetShopDimensions.cardRadius),
    ),
  );

  final IconData icon;

  const PetShopItemIcon({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: kPetShopDimensions.foodIconBoxSize,
      height: kPetShopDimensions.foodIconBoxSize,
      decoration: _decoration,
      child: Icon(
        icon,
        color: tertiaryColor,
        size: kPetShopDimensions.foodIconSize,
      ),
    );
  }
}

/// Etiqueta «Próximamente» de lo que todavía no se puede usar.
class ComingSoonChip extends StatelessWidget {
  static final BoxDecoration _decoration = BoxDecoration(
    color: progressBarBackgroundColor,
    borderRadius: BorderRadius.all(
      Radius.circular(kPetShopDimensions.cardRadius),
    ),
  );

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: textSecondaryColor,
  );

  const ComingSoonChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: kPetShopDimensions.chipHorizontalPadding,
        vertical: kPetShopDimensions.chipVerticalPadding,
      ),
      decoration: _decoration,
      child: Text(kPetStrings.comingSoonLabel, style: _labelStyle),
    );
  }
}
