import 'package:flutter/material.dart';

import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/pet_constants.dart';
import 'feed_pet_button.dart';

class PetProgressSection extends StatelessWidget {
  final int level;
  final int experience;
  final int requiredExperience;
  final bool isMaxLevel;
  final AppUuid userId;
  final int coins;

  /// Se llama tras alimentar, para refrescar saldo, nivel y XP.
  final VoidCallback? onFed;
  final FeedPetControllerFactory? feedControllerFactory;

  const PetProgressSection({
    super.key,
    required this.level,
    required this.experience,
    required this.requiredExperience,
    required this.isMaxLevel,
    required this.userId,
    required this.coins,
    this.onFed,
    this.feedControllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PetLevelProgress(
          level: level,
          experience: experience,
          requiredExperience: requiredExperience,
          isMaxLevel: isMaxLevel,
        ),
        SizedBox(height: kAppSpacing.spacingDefault),
        FeedPetButton(
          userId: userId,
          coins: coins,
          onFed: onFed,
          controllerFactory: feedControllerFactory,
        ),
      ],
    );
  }
}

/// Nivel y barra de XP de la mascota.
class PetLevelProgress extends StatelessWidget {
  final int level;
  final int experience;
  final int requiredExperience;
  final bool isMaxLevel;

  const PetLevelProgress({
    super.key,
    required this.level,
    required this.experience,
    required this.requiredExperience,
    required this.isMaxLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _LevelBadge(level: level),
        SizedBox(height: kAppSpacing.spacingCompact),
        _XpProgressBar(
          experience: experience,
          requiredExperience: requiredExperience,
          isMaxLevel: isMaxLevel,
        ),
      ],
    );
  }
}

class _LevelBadge extends StatelessWidget {
  static final EdgeInsets _badgePadding = EdgeInsets.symmetric(
    horizontal: kPetProgressDimensions.levelBadgeHorizontalPadding,
    vertical: kPetProgressDimensions.levelBadgeVerticalPadding,
  );

  static const BorderRadius _badgeRadius = BorderRadius.all(
    Radius.circular(16.0),
  );

  static const BoxDecoration _badgeDecoration = BoxDecoration(
    color: primaryColor,
    borderRadius: _badgeRadius,
  );

  static const TextStyle _levelTextStyle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w700,
    color: whiteColor,
  );

  static const TextStyle _labelTextStyle = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: textPrimaryColor,
  );

  final int level;

  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: _badgePadding,
          decoration: _badgeDecoration,
          child: Text(levelLabelFor(level), style: _levelTextStyle),
        ),
        SizedBox(width: kAppSpacing.spacingTiny),
        Flexible(child: Text(kPetStrings.levelTitle, style: _labelTextStyle)),
      ],
    );
  }
}

class _XpProgressBar extends StatelessWidget {
  static final double _barHeight = kPetProgressDimensions.progressBarHeight;

  static const BorderRadius _barRadius = BorderRadius.all(Radius.circular(6.0));

  static const TextStyle _xpTitleStyle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.bold,
    color: textSecondaryColor,
  );

  static const TextStyle _xpValueStyle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: textSecondaryColor,
  );

  static const double _fullProgress = 1.0;
  static const double _emptyProgress = 0.0;

  final int experience;
  final int requiredExperience;
  final bool isMaxLevel;

  const _XpProgressBar({
    required this.experience,
    required this.requiredExperience,
    required this.isMaxLevel,
  });

  String get _valueLabel => isMaxLevel
      ? kPetStrings.maxLevelLabel
      : experienceLabel(experience: experience, goal: requiredExperience);

  // Limitado a [0, 1]: una mascota creada con la fórmula anterior puede tener
  // más XP que el requisito actual hasta su siguiente ganancia de XP.
  double get _progress => isMaxLevel
      ? _fullProgress
      : (experience / requiredExperience).clamp(_emptyProgress, _fullProgress);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(kPetStrings.xpTitle, style: _xpTitleStyle),
            Text(_valueLabel, style: _xpValueStyle),
          ],
        ),
        SizedBox(height: kAppSpacing.spacingTiny),
        ClipRRect(
          borderRadius: _barRadius,
          child: LinearProgressIndicator(
            value: _progress,
            minHeight: _barHeight,
            backgroundColor: progressBarBackgroundColor,
            valueColor: const AlwaysStoppedAnimation<Color>(primaryColor),
          ),
        ),
      ],
    );
  }
}
