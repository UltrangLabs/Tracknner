import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/widgets/reload_on_signal.dart';
import '../../../../profile/profile_module.dart';
import '../../domain/entities/pet.dart';
import '../../domain/services/progression_rules.dart';
import '../constants/pet_constants.dart';
import '../constants/pet_keys.dart';
import '../controllers/pet_screen_controller.dart';
import '../widgets/accessories_coming_soon_card.dart';
import '../widgets/feed_pet_button.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/pet_food_section.dart';
import '../widgets/pet_progress_section.dart';

typedef PetScreenControllerFactory = PetScreenController Function();

/// Pestaña «Mascota»: la mascota con su progreso, la tienda de comida y la
/// casilla de ropa y accesorios. [refreshSignal] avisa de cambios hechos en
/// otra pestaña; [onFed], de que se alimentó aquí.
class PetScreen extends StatelessWidget {
  final Listenable? refreshSignal;
  final VoidCallback? onFed;
  final PetScreenControllerFactory? controllerFactory;
  final FeedPetControllerFactory? feedControllerFactory;

  const PetScreen({
    super.key,
    this.refreshSignal,
    this.onFed,
    this.controllerFactory,
    this.feedControllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PetScreenController>(
      create: (_) {
        final PetScreenController controller =
            controllerFactory?.call() ?? sl<PetScreenController>();
        Future<void>.microtask(controller.load);
        return controller;
      },
      child: Builder(
        builder: (context) => ReloadOnSignal(
          signal: refreshSignal,
          onSignal: context.read<PetScreenController>().refresh,
          child: Scaffold(
            key: PetKeys.petScreen,
            backgroundColor: surfaceBackgroundColor,
            body: SafeArea(
              child: _PetScreenBody(
                onFed: onFed,
                feedControllerFactory: feedControllerFactory,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PetScreenBody extends StatelessWidget {
  final VoidCallback? onFed;
  final FeedPetControllerFactory? feedControllerFactory;

  const _PetScreenBody({
    required this.onFed,
    required this.feedControllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    final PetScreenController controller = context.watch<PetScreenController>();
    final PetScreenData? data = controller.data;

    if (controller.errorMessage != null && data == null) {
      return _PetScreenError(
        key: PetKeys.petScreenError,
        message: controller.errorMessage!,
        onRetry: controller.load,
      );
    }

    if (data == null) {
      return const Center(
        key: PetKeys.petScreenLoading,
        child: CircularProgressIndicator(color: primaryColor),
      );
    }

    return _PetScreenContent(
      data: data,
      onFed: () {
        controller.refresh();
        onFed?.call();
      },
      feedControllerFactory: feedControllerFactory,
    );
  }
}

class _PetScreenContent extends StatelessWidget {
  static final EdgeInsets _screenPadding = EdgeInsets.symmetric(
    horizontal: kAppSpacing.screenHorizontalPadding,
    vertical: kAppSpacing.screenVerticalPadding,
  );

  final PetScreenData data;
  final VoidCallback onFed;
  final FeedPetControllerFactory? feedControllerFactory;

  const _PetScreenContent({
    required this.data,
    required this.onFed,
    required this.feedControllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    final Pet pet = data.pet;

    return SingleChildScrollView(
      padding: _screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PetHeader(pet: pet, coins: data.user.virtualCoins),
          SizedBox(height: kAppSpacing.spacingDefault),
          Center(child: PetAvatar(imagePath: pet.imageAssetName)),
          SizedBox(height: kAppSpacing.spacingSmall),
          PetLevelProgress(
            level: pet.level,
            experience: pet.experience,
            requiredExperience: requiredExperienceFor(pet.level),
            isMaxLevel: isMaxLevel(pet.level),
          ),
          SizedBox(height: kAppSpacing.spacingLarge),
          PetFoodSection(
            userId: data.user.id,
            coins: data.user.virtualCoins,
            foods: data.foods,
            onFed: onFed,
            feedControllerFactory: feedControllerFactory,
          ),
          SizedBox(height: kAppSpacing.spacingLarge),
          const AccessoriesComingSoonCard(),
          SizedBox(height: kAppSpacing.spacingCompact),
        ],
      ),
    );
  }
}

class _PetHeader extends StatelessWidget {
  static const TextStyle _nameStyle = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );

  static const TextStyle _breedStyle = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w600,
    color: tertiaryColor,
  );

  final Pet pet;
  final int coins;

  const _PetHeader({required this.pet, required this.coins});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pet.name, style: _nameStyle),
              SizedBox(height: kAppSpacing.spacingMicro),
              Text(pet.breed, style: _breedStyle),
            ],
          ),
        ),
        CoinBalanceChip(coins: coins),
      ],
    );
  }
}

class _PetScreenError extends StatelessWidget {
  static const TextStyle _errorStyle = TextStyle(color: inputErrorColor);

  final String message;
  final VoidCallback onRetry;

  const _PetScreenError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: _errorStyle, textAlign: TextAlign.center),
          SizedBox(height: kAppSpacing.spacingGap),
          TextButton(onPressed: onRetry, child: Text(kPetStrings.retryLabel)),
        ],
      ),
    );
  }
}
