import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/tracking_constants.dart';
import '../constants/tracking_keys.dart';
import 'hold_to_confirm_button.dart';
import 'slide_to_unlock.dart';

/// Controles de la carrera en curso: pausar o reanudar en el centro, y abajo
/// finalizar o, con la pantalla bloqueada, el deslizador para desbloquear.
/// Con [isEnabled] en `false` (guardando o bloqueada) nada responde.
class SessionControls extends StatelessWidget {
  final bool isPaused;
  final bool isLocked;
  final bool isEnabled;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onFinish;
  final VoidCallback onUnlock;
  final Widget? errorBanner;

  const SessionControls({
    super.key,
    required this.isPaused,
    required this.isLocked,
    required this.isEnabled,
    required this.onPause,
    required this.onResume,
    required this.onFinish,
    required this.onUnlock,
    this.errorBanner,
  });

  @override
  Widget build(BuildContext context) {
    final bool canAct = isEnabled && !isLocked;

    return Column(
      children: [
        _PauseResumeControl(
          isPaused: isPaused,
          onConfirmed: canAct ? (isPaused ? onResume : onPause) : null,
        ),
        SizedBox(height: kAppSpacing.spacingLarge),
        if (errorBanner case final Widget banner) ...[
          banner,
          SizedBox(height: kAppSpacing.spacingCompact),
        ],
        if (isLocked)
          SlideToUnlock(
            holdDuration: kTrackingHoldDurations.unlock,
            onUnlocked: onUnlock,
          )
        else
          _FinishControl(onConfirmed: canAct ? onFinish : null),
      ],
    );
  }
}

class _PauseResumeControl extends StatelessWidget {
  final bool isPaused;
  final VoidCallback? onConfirmed;

  const _PauseResumeControl({
    required this.isPaused,
    required this.onConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    final String label = isPaused
        ? kTrackingStrings.resumeLabel
        : kTrackingStrings.pauseLabel;

    return Column(
      children: [
        HoldToConfirmButton(
          key: TrackingKeys.pauseResumeButton,
          holdDuration: kTrackingHoldDurations.pauseResume,
          onConfirmed: onConfirmed,
          shape: HoldButtonShape.circle,
          color: runControlColor,
          fillColor: primaryColor,
          semanticLabel: label,
          child: Icon(
            isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            color: whiteColor,
            size: kTrackingDimensions.controlIconSize,
          ),
        ),
        SizedBox(height: kAppSpacing.spacingTiny),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: textSecondaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FinishControl extends StatelessWidget {
  final VoidCallback? onConfirmed;

  const _FinishControl({required this.onConfirmed});

  @override
  Widget build(BuildContext context) {
    return HoldToConfirmButton(
      key: TrackingKeys.finishButton,
      holdDuration: kTrackingHoldDurations.finish,
      onConfirmed: onConfirmed,
      shape: HoldButtonShape.pill,
      color: primaryColor,
      fillColor: septarianColor,
      semanticLabel: kTrackingStrings.finishLabel,
      // En pantallas angostas el texto no cabe en una línea: se achica en vez
      // de desbordarse.
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: kAppSpacing.spacingGap),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline_rounded, color: whiteColor),
              SizedBox(width: kAppSpacing.spacingTiny),
              Text(
                kTrackingStrings.finishLabel,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: whiteColor, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
