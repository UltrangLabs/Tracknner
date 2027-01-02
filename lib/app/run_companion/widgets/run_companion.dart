import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/injection_container.dart';
import '../../../modules/activity/activity_module.dart';
import '../../../modules/pet/pet_module.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../constants/run_companion_constants.dart';
import '../controllers/run_companion_controller.dart';

/// Builder que `app/router` pasa a las pantallas de la carrera.
Widget buildRunCompanion(BuildContext context, RunCompanionState state) {
  return RunCompanion(state: state);
}

/// La mascota del usuario corre con él: rebota al correr, espera en pausa y
/// celebra al terminar. Si no hay mascota o falla la carga, no muestra nada.
class RunCompanion extends StatelessWidget {
  final RunCompanionState state;
  final RunCompanionController Function()? controllerFactory;

  const RunCompanion({super.key, required this.state, this.controllerFactory});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RunCompanionController>(
      create: (_) => _createController(),
      child: _RunCompanionBody(state: state),
    );
  }

  RunCompanionController _createController() {
    final RunCompanionController controller =
        controllerFactory?.call() ?? sl<RunCompanionController>();

    Future<void>.microtask(controller.load);
    return controller;
  }
}

class _RunCompanionBody extends StatelessWidget {
  final RunCompanionState state;

  const _RunCompanionBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final Pet? pet = context.watch<RunCompanionController>().data;

    if (pet == null) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CompanionMotion(
          state: state,
          child: SizedBox.square(
            dimension: kRunCompanionDimensions.avatarSize,
            child: FittedBox(child: PetAvatar(imagePath: pet.imageAssetName)),
          ),
        ),
        SizedBox(height: kAppSpacing.spacingTiny),
        Text(
          _captionFor(pet.name),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: textSecondaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _captionFor(String petName) {
    return switch (state) {
      RunCompanionState.ready => readyCaptionFor(petName),
      RunCompanionState.running => runningCaptionFor(petName),
      RunCompanionState.paused => pausedCaptionFor(petName),
      RunCompanionState.finished => kFinishedCaption,
    };
  }
}

/// Movimiento según el estado: rebote en bucle al correr, un salto al
/// terminar, y quieta (atenuada en pausa) en los demás.
class _CompanionMotion extends StatefulWidget {
  final RunCompanionState state;
  final Widget child;

  const _CompanionMotion({required this.state, required this.child});

  @override
  State<_CompanionMotion> createState() => _CompanionMotionState();
}

class _CompanionMotionState extends State<_CompanionMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _syncMotion();
  }

  @override
  void didUpdateWidget(_CompanionMotion oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.state != widget.state) {
      _syncMotion();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _syncMotion() {
    switch (widget.state) {
      case RunCompanionState.running:
        _motion.duration = kRunCompanionDurations.bounce;
        _motion.repeat(reverse: true);
      case RunCompanionState.finished:
        _motion.duration = kRunCompanionDurations.celebration;
        _motion.forward(from: 0).then((_) => _settle());
      case RunCompanionState.ready:
      case RunCompanionState.paused:
        _settle();
    }
  }

  void _settle() {
    if (mounted) {
      _motion.value = 0;
    }
  }

  /// Al terminar sube y baja una vez; al correr rebota entre el suelo y la
  /// altura del rebote.
  double get _lift {
    final double progress = _motion.value;

    return widget.state == RunCompanionState.finished
        ? kRunCompanionDimensions.celebrationJumpHeight *
              math.sin(math.pi * progress)
        : kRunCompanionDimensions.bounceHeight *
              Curves.easeInOut.transform(progress);
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.state == RunCompanionState.paused
          ? kRunCompanionDimensions.pausedOpacity
          : 1,
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, child) =>
            Transform.translate(offset: Offset(0, -_lift), child: child),
        child: widget.child,
      ),
    );
  }
}
