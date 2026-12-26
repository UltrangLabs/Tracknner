import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/tracking_constants.dart';
import '../constants/tracking_keys.dart';

/// Chip de la esquina: «Sesión activa» o «En pausa».
class RunStatusChip extends StatelessWidget {
  final bool isPaused;

  const RunStatusChip({super.key, required this.isPaused});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: TrackingKeys.statusChip,
      decoration: BoxDecoration(
        color: isPaused ? progressBarBackgroundColor : secondaryColor,
        borderRadius: BorderRadius.circular(kTrackingDimensions.chipRadius),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: kAppSpacing.spacingWideGap,
          vertical: kAppSpacing.spacingInline,
        ),
        child: Text(
          isPaused ? kTrackingStrings.pausedChip : kTrackingStrings.activeChip,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: isPaused ? textSecondaryColor : septarianColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Línea de estado sobre el cronómetro: «Carrera en curso...» o «En pausa».
class RunStatusLine extends StatelessWidget {
  final bool isPaused;

  const RunStatusLine({super.key, required this.isPaused});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isPaused ? Icons.pause_circle_outline_rounded : Icons.show_chart,
          color: isPaused ? textSecondaryColor : primaryColor,
        ),
        SizedBox(width: kAppSpacing.spacingTiny),
        Text(
          isPaused
              ? kTrackingStrings.pausedStatus
              : kTrackingStrings.runningStatus,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: textSecondaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
