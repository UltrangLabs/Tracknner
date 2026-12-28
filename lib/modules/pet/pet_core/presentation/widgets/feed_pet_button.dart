import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../domain/entities/pet_food.dart';
import '../constants/pet_constants.dart';
import '../constants/pet_keys.dart';
import '../controllers/feed_pet_controller.dart';
import 'feed_pet_and_celebrate.dart';

typedef FeedPetControllerFactory = FeedPetController Function();

/// Botón «Alimentar»: cobra la comida del catálogo y suma su XP. Llama a
/// [onFed] tras alimentar, para que quien lo usa refresque saldo y mascota.
class FeedPetButton extends StatelessWidget {
  final AppUuid userId;
  final int coins;
  final VoidCallback? onFed;
  final FeedPetControllerFactory? controllerFactory;

  const FeedPetButton({
    super.key,
    required this.userId,
    required this.coins,
    this.onFed,
    this.controllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<FeedPetController>(
      create: (_) {
        final FeedPetController controller =
            controllerFactory?.call() ?? sl<FeedPetController>();
        Future<void>.microtask(controller.load);
        return controller;
      },
      child: _FeedPetAction(userId: userId, coins: coins, onFed: onFed),
    );
  }
}

class _FeedPetAction extends StatelessWidget {
  static const TextStyle _rewardStyle = TextStyle(
    fontSize: 12.0,
    color: textSecondaryColor,
  );

  static const TextStyle _messageStyle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: tertiaryColor,
  );

  final AppUuid userId;
  final int coins;
  final VoidCallback? onFed;

  const _FeedPetAction({
    required this.userId,
    required this.coins,
    required this.onFed,
  });

  @override
  Widget build(BuildContext context) {
    final FeedPetController controller = context.watch<FeedPetController>();
    final PetFood? food = controller.data;
    final String? message = controller.notice ?? controller.errorMessage;
    final bool canFeed = food != null && !controller.isLoading;
    // Sin comida cargada todavía no se sabe el precio: se muestra normal.
    final bool canAfford = food == null || coins >= food.price;

    return Column(
      children: [
        _FeedButtonFrame(
          price: food?.price,
          canAfford: canAfford,
          onPressed: canFeed
              ? () => feedPetAndCelebrate(
                  context: context,
                  controller: controller,
                  userId: userId,
                  coins: coins,
                  onFed: onFed,
                )
              : null,
        ),
        if (food != null) ...[
          SizedBox(height: kAppSpacing.spacingMicro),
          Text(
            foodRewardLabel(foodId: food.foodId, experience: food.experience),
            style: _rewardStyle,
          ),
        ],
        if (message != null) ...[
          SizedBox(height: kAppSpacing.spacingTiny),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: kPetProgressDimensions.feedMessageMaxWidth,
            ),
            child: Text(
              message,
              key: PetKeys.feedMessage,
              style: _messageStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
}

class _FeedButtonFrame extends StatelessWidget {
  static final EdgeInsets _buttonPadding = EdgeInsets.symmetric(
    horizontal: kPetProgressDimensions.feedButtonHorizontalPadding,
    vertical: kPetProgressDimensions.feedButtonVerticalPadding,
  );

  static const BorderRadius _buttonRadius = BorderRadius.all(
    Radius.circular(24.0),
  );

  static final ShapeBorder _buttonShape = RoundedRectangleBorder(
    borderRadius: _buttonRadius,
    side: BorderSide(
      color: petHaloBorderColor,
      width: kPetProgressDimensions.feedButtonBorderWidth,
    ),
  );

  static const double _actionFontSize = 14.0;

  static const String _pricePlaceholder = '–';

  final int? price;
  final VoidCallback? onPressed;

  /// Con `false` el botón toma un tono apagado: las monedas no alcanzan.
  final bool canAfford;

  const _FeedButtonFrame({
    required this.price,
    required this.onPressed,
    required this.canAfford,
  });

  Color get _backgroundColor =>
      canAfford ? whiteColor : unaffordableButtonColor;

  Color get _contentColor =>
      canAfford ? textPrimaryColor : unaffordableContentColor;

  Color get _accentColor => canAfford ? primaryColor : unaffordableContentColor;

  Color get _iconColor => canAfford ? tertiaryColor : unaffordableContentColor;

  @override
  Widget build(BuildContext context) {
    final TextStyle actionTextStyle = TextStyle(
      fontSize: _actionFontSize,
      fontWeight: FontWeight.w600,
      color: _contentColor,
    );
    final TextStyle costTextStyle = TextStyle(
      fontSize: _actionFontSize,
      fontWeight: FontWeight.bold,
      color: _contentColor,
    );

    return Material(
      color: _backgroundColor,
      shape: _buttonShape,
      child: InkWell(
        key: PetKeys.feedButton,
        customBorder: _buttonShape,
        onTap: onPressed,
        child: Padding(
          padding: _buttonPadding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.restaurant_outlined,
                color: _iconColor,
                size: kPetProgressDimensions.feedActionIconSize,
              ),
              SizedBox(width: kAppSpacing.spacingTiny),
              Text(kPetStrings.feedButtonTitle, style: actionTextStyle),
              SizedBox(width: kAppSpacing.spacingTiny),
              Text(
                kPetStrings.bulletSeparator,
                style: const TextStyle(color: textSecondaryColor),
              ),
              SizedBox(width: kAppSpacing.spacingTiny),
              Icon(
                Icons.monetization_on_rounded,
                color: _accentColor,
                size: kPetProgressDimensions.feedCoinIconSize,
              ),
              SizedBox(width: kAppSpacing.spacingMicro),
              Text(
                price?.toString() ?? _pricePlaceholder,
                style: costTextStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
