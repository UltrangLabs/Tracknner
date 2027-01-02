import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../domain/entities/pet_food.dart';
import '../constants/pet_constants.dart';
import '../constants/pet_keys.dart';
import 'pet_shop_parts.dart';

/// Una comida de la tienda: ícono, nombre, XP y precio. Si no está
/// disponible se atenúa y muestra «Próximamente».
class PetFoodCard extends StatelessWidget {
  static const TextStyle _nameStyle = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    color: textPrimaryColor,
  );

  static const TextStyle _detailStyle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: textSecondaryColor,
  );

  final PetFood food;

  /// `null` deshabilita el botón, p. ej. mientras se alimenta.
  final VoidCallback? onFeed;

  /// Con `false` el botón toma un tono apagado: las monedas no alcanzan.
  /// Sigue respondiendo, para mostrar el aviso de monedas.
  final bool canAfford;

  const PetFoodCard({
    super.key,
    required this.food,
    required this.onFeed,
    required this.canAfford,
  });

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      padding: EdgeInsets.all(kAppSpacing.spacingGap),
      decoration: kPetShopCardDecoration,
      child: Row(
        children: [
          PetShopItemIcon(icon: foodIconFor(food.foodId)),
          SizedBox(width: kAppSpacing.spacingGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(foodNameFor(food.foodId), style: _nameStyle),
                SizedBox(height: kAppSpacing.spacingMicro),
                // En pantallas angostas el precio baja a otra línea.
                Wrap(
                  spacing: kAppSpacing.spacingTiny,
                  runSpacing: kAppSpacing.spacingMicro,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      experienceGainLabel(food.experience),
                      style: _detailStyle,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.monetization_on_rounded,
                          color: primaryColor,
                          size: kPetShopDimensions.coinIconSize,
                        ),
                        SizedBox(width: kAppSpacing.spacingMicro),
                        Text('${food.price}', style: _detailStyle),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: kAppSpacing.spacingTiny),
          if (food.isAvailable)
            ElevatedButton(
              key: PetKeys.foodFeedButton,
              style: ElevatedButton.styleFrom(
                backgroundColor: canAfford
                    ? primaryColor
                    : unaffordableButtonColor,
                foregroundColor: canAfford
                    ? textPrimaryColor
                    : unaffordableContentColor,
                elevation: canAfford ? null : 0,
              ),
              onPressed: onFeed,
              child: Text(kPetStrings.feedFoodLabel),
            )
          else
            const ComingSoonChip(key: PetKeys.foodComingSoon),
        ],
      ),
    );

    if (food.isAvailable) {
      return card;
    }

    return Opacity(opacity: kPetShopDimensions.comingSoonOpacity, child: card);
  }
}
