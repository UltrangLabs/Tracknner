import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/domain/types/app_uuid.dart';
import '../../../modules/pet/pet_module.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../constants/run_companion_constants.dart';
import '../controllers/run_companion_controller.dart';

/// Builder que `app/router` pasa a las pantallas del historial.
Widget buildRunPetBadge(BuildContext context, AppUuid petId) {
  return RunPetBadge(petId: petId);
}

/// Carga la mascota del usuario una sola vez para toda una pantalla del
/// historial; los [RunPetBadge] debajo la leen de aquí.
class RunPetScope extends StatelessWidget {
  final Widget child;
  final RunCompanionController Function()? controllerFactory;

  const RunPetScope({super.key, required this.child, this.controllerFactory});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RunCompanionController>(
      create: (_) {
        final RunCompanionController controller =
            controllerFactory?.call() ?? sl<RunCompanionController>();
        Future<void>.microtask(controller.load);
        return controller;
      },
      child: child,
    );
  }
}

/// La mascota que corrió una carrera, pequeña y con su nombre. No muestra
/// nada si aún no cargó o si ya no es la mascota del usuario.
class RunPetBadge extends StatelessWidget {
  static final TextStyle _nameStyle = TextStyle(
    fontSize: kRunPetBadgeDimensions.nameFontSize,
    fontWeight: FontWeight.w600,
    color: textSecondaryColor,
  );

  final AppUuid petId;

  const RunPetBadge({super.key, required this.petId});

  @override
  Widget build(BuildContext context) {
    final Pet? pet = context.watch<RunCompanionController>().data;

    if (pet == null || pet.id != petId) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: kRunPetBadgeDimensions.avatarSize,
          child: FittedBox(child: PetAvatar(imagePath: pet.imageAssetName)),
        ),
        SizedBox(height: kAppSpacing.spacingMicro),
        Text(pet.name, style: _nameStyle),
      ],
    );
  }
}
