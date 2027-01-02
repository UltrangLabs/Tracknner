import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../domain/entities/run_session.dart';
import '../constants/tracking_constants.dart';
import '../constants/tracking_keys.dart';

/// Estado mínimo al terminar, mientras nadie más reaccione a la carrera.
class RunFinishedView extends StatelessWidget {
  final RunSession run;
  final VoidCallback onBack;

  const RunFinishedView({super.key, required this.run, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      key: TrackingKeys.finishedView,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.flag_rounded,
          color: primaryColor,
          size: kTrackingDimensions.finishedIconSize,
        ),
        SizedBox(height: kAppSpacing.spacingCompact),
        Text(
          kTrackingStrings.finishedTitle,
          style: textTheme.headlineSmall?.copyWith(
            color: textPrimaryColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: kAppSpacing.spacingTiny),
        Text(
          kTrackingStrings.finishedSubtitle,
          style: textTheme.bodyMedium?.copyWith(color: textSecondaryColor),
        ),
        SizedBox(height: kAppSpacing.spacingMedium),
        Text(
          formatElapsed(run.duration),
          style: textTheme.displayMedium?.copyWith(
            color: primaryColor,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SizedBox(height: kAppSpacing.spacingLarge),
        FilledButton(
          key: TrackingKeys.backButton,
          onPressed: onBack,
          style: FilledButton.styleFrom(backgroundColor: primaryColor),
          child: Text(kTrackingStrings.backLabel),
        ),
      ],
    );
  }
}
