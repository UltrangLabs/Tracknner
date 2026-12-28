// Pet avatar and halo constants
const kPetAvatarDimensions = (
  haloSize: 200.0,
  haloBorderWidth: 2.0,
  imageWidth: 140.0,
  imageHeight: 100.0,
  imageRadius: 16.0,
);

// Sparkle particle constants
const kSparkleDimensions = (
  largeSize: 20.0,
  smallSize: 16.0,
  topOffset: 24.0,
  rightOffset: 28.0,
  bottomOffset: 30.0,
  leftOffset: 26.0,
);

// Pet level, XP, and action button constants
const kPetProgressDimensions = (
  levelBadgeHorizontalPadding: 12.0,
  levelBadgeVerticalPadding: 4.0,
  progressBarHeight: 8.0,
  feedButtonHorizontalPadding: 20.0,
  feedButtonVerticalPadding: 10.0,
  feedButtonBorderWidth: 1.5,
  feedActionIconSize: 18.0,
  feedCoinIconSize: 16.0,
  feedMessageMaxWidth: 260.0,
  levelUpModalWidth: 320.0,
  levelUpModalHeight: 340.0,
  levelUpIconSize: 56.0,
);

// Pet carousel dimensions
const kPetCarouselDimensions = (
  bannerRadius: 20.0,
  bannerHeight: 220.0,
  bannerBorderWidth: 1.5,
  stageHeight: 190.0,
  petImageWidth: 150.0,
  petImageHeight: 110.0,
  petImageRadius: 18.0,
  haloSize: 180.0,
  haloBorderWidth: 2.0,
  navButtonSize: 42.0,
  navIconSize: 22.0,
  navButtonElevation: 2.0,
  indicatorDotSize: 8.0,
  indicatorActiveDotWidth: 20.0,
  indicatorSpacing: 6.0,
  indicatorRadius: 4.0,
  badgePaddingHorizontal: 12.0,
  badgePaddingVertical: 4.0,
  badgeRadius: 16.0,
  transitionDurationMs: 300,
);

// Pet widgets copy
const kPetStrings = (
  levelTitle: 'Corredor constante',
  xpTitle: 'XP',
  maxLevelLabel: 'MAX',
  feedButtonTitle: 'Alimentar',
  noFoodAvailable: 'No hay comida disponible por ahora',
  notEnoughCoins: 'Completa más misiones para ganar monedas',
  levelUpSubtitle: 'Tu mascota creció gracias a tus carreras',
  levelUpCloseLabel: '¡Genial!',
  bulletSeparator: '•',
  previousPetTooltip: 'Mascota anterior',
  nextPetTooltip: 'Mascota siguiente',
  selectedBadgeText: 'Seleccionado',
);

String levelLabelFor(int level) => 'LVL $level';

String experienceLabel({required int experience, required int goal}) {
  return '$experience / $goal';
}

// Nombres de la comida por `foodId`; la base guarda solo datos de negocio.
const Map<String, String> kPetFoodNames = {
  'basic_cookie': 'Galleta básica',
  'kibble': 'Croquetas',
  'energy_steak': 'Filete energético',
  'champion_feast': 'Festín de campeón',
};

const String _unknownFoodName = 'Comida';

String foodNameFor(String foodId) => kPetFoodNames[foodId] ?? _unknownFoodName;

String foodRewardLabel({required String foodId, required int experience}) {
  return '${foodNameFor(foodId)} · +$experience XP';
}

String levelUpTitleFor(int level) => '¡Subiste a nivel $level!';
