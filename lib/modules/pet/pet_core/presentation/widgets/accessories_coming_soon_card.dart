import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/pet_constants.dart';
import '../constants/pet_keys.dart';
import 'pet_shop_parts.dart';

/// Casilla de ropa y accesorios, que todavía no se pueden comprar (HU 3.4).
class AccessoriesComingSoonCard extends StatelessWidget {
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    color: textPrimaryColor,
  );

  static const TextStyle _subtitleStyle = TextStyle(
    fontSize: 12.0,
    color: textSecondaryColor,
  );

  const AccessoriesComingSoonCard({super.key = PetKeys.accessoriesComingSoon});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: kPetShopDimensions.comingSoonOpacity,
      child: Container(
        padding: EdgeInsets.all(kAppSpacing.spacingGap),
        decoration: kPetShopCardDecoration,
        child: Row(
          children: [
            const PetShopItemIcon(icon: Icons.checkroom_outlined),
            SizedBox(width: kAppSpacing.spacingGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(kPetStrings.accessoriesTitle, style: _titleStyle),
                  SizedBox(height: kAppSpacing.spacingMicro),
                  Text(kPetStrings.accessoriesSubtitle, style: _subtitleStyle),
                ],
              ),
            ),
            SizedBox(width: kAppSpacing.spacingTiny),
            const ComingSoonChip(),
          ],
        ),
      ),
    );
  }
}
