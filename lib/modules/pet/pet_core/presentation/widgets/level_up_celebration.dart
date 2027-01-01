import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/widgets/window_modal.dart';
import '../constants/pet_constants.dart';
import '../constants/pet_keys.dart';

/// Celebra que la mascota subió a [level] (HU 3.3).
class LevelUpCelebration extends StatelessWidget {
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 22.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );

  static const TextStyle _subtitleStyle = TextStyle(
    fontSize: 14.0,
    color: textSecondaryColor,
  );

  static const TextStyle _buttonLabelStyle = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
  );

  final int level;

  const LevelUpCelebration({super.key, required this.level});

  static Future<void> show({
    required BuildContext context,
    required int level,
  }) {
    return WindowModal.show<void>(
      context: context,
      width: kPetProgressDimensions.levelUpModalWidth,
      height: kPetProgressDimensions.levelUpModalHeight,
      child: LevelUpCelebration(key: PetKeys.levelUpCelebration, level: level),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Con texto grande, el contenido se desplaza en vez de desbordarse.
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.celebration_rounded,
            color: primaryColor,
            size: kPetProgressDimensions.levelUpIconSize,
          ),
          SizedBox(height: kAppSpacing.spacingCompact),
          Text(
            levelUpTitleFor(level),
            style: _titleStyle,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: kAppSpacing.spacingTiny),
          Text(
            kPetStrings.levelUpSubtitle,
            style: _subtitleStyle,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: kAppSpacing.spacingDefault),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: PetKeys.levelUpCloseButton,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: textPrimaryColor,
              ),
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(
                kPetStrings.levelUpCloseLabel,
                style: _buttonLabelStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
