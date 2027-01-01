import 'package:flutter/widgets.dart';

import '../../../../../core/domain/types/app_uuid.dart';
import '../../domain/entities/pet_food.dart';
import '../../domain/entities/pet_progress.dart';
import '../controllers/feed_pet_controller.dart';
import 'level_up_celebration.dart';

/// Alimenta con [controller], avisa con [onFed] y celebra si la mascota
/// subió de nivel. Lo comparten el botón del Inicio y la tienda de comida.
Future<void> feedPetAndCelebrate({
  required BuildContext context,
  required FeedPetController controller,
  required AppUuid userId,
  required int coins,
  required VoidCallback? onFed,
  PetFood? food,
}) async {
  final PetProgress? progress = await controller.feed(
    userId: userId,
    coins: coins,
    food: food,
  );

  if (progress == null) {
    return;
  }

  onFed?.call();

  if (progress.levelsGained > 0 && context.mounted) {
    await LevelUpCelebration.show(context: context, level: progress.level);
  }
}
