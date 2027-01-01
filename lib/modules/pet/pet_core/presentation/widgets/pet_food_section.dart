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
import 'feed_pet_button.dart';
import 'pet_food_card.dart';

/// Tienda de comida de «Mascota»: todo el catálogo, y alimentar con lo que
/// está disponible. Llama a [onFed] tras alimentar.
class PetFoodSection extends StatelessWidget {
  final AppUuid userId;
  final int coins;
  final List<PetFood> foods;
  final VoidCallback? onFed;
  final FeedPetControllerFactory? feedControllerFactory;

  const PetFoodSection({
    super.key,
    required this.userId,
    required this.coins,
    required this.foods,
    this.onFed,
    this.feedControllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<FeedPetController>(
      create: (_) => feedControllerFactory?.call() ?? sl<FeedPetController>(),
      child: _FoodList(
        userId: userId,
        coins: coins,
        foods: foods,
        onFed: onFed,
      ),
    );
  }
}

class _FoodList extends StatelessWidget {
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );

  static const TextStyle _messageStyle = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w600,
    color: tertiaryColor,
  );

  final AppUuid userId;
  final int coins;
  final List<PetFood> foods;
  final VoidCallback? onFed;

  const _FoodList({
    required this.userId,
    required this.coins,
    required this.foods,
    required this.onFed,
  });

  @override
  Widget build(BuildContext context) {
    final FeedPetController controller = context.watch<FeedPetController>();
    final String? message = controller.notice ?? controller.errorMessage;

    return Column(
      key: PetKeys.foodCatalog,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kPetStrings.foodSectionTitle, style: _titleStyle),
        if (message != null) ...[
          SizedBox(height: kAppSpacing.spacingTiny),
          Text(message, key: PetKeys.feedMessage, style: _messageStyle),
        ],
        for (final PetFood food in foods) ...[
          SizedBox(height: kAppSpacing.spacingGap),
          PetFoodCard(
            key: ValueKey<String>(food.foodId),
            food: food,
            canAfford: coins >= food.price,
            onFeed: controller.isLoading
                ? null
                : () => feedPetAndCelebrate(
                    context: context,
                    controller: controller,
                    userId: userId,
                    coins: coins,
                    onFed: onFed,
                    food: food,
                  ),
          ),
        ],
      ],
    );
  }
}
