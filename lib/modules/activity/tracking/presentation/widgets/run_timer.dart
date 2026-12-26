import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../constants/tracking_constants.dart';
import '../constants/tracking_keys.dart';

/// Cronómetro de la carrera. El [Timer] solo refresca la vista: el tiempo
/// siempre sale de [activeDurationNow], calculado con marcas de tiempo.
class RunTimer extends StatefulWidget {
  final Duration Function() activeDurationNow;
  final bool isRunning;
  final bool isMuted;

  const RunTimer({
    super.key,
    required this.activeDurationNow,
    required this.isRunning,
    this.isMuted = false,
  });

  @override
  State<RunTimer> createState() => _RunTimerState();
}

class _RunTimerState extends State<RunTimer> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(RunTimer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isRunning != widget.isRunning) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _syncTicker() {
    _ticker?.cancel();
    _ticker = widget.isRunning
        ? Timer.periodic(kTrackingDurations.timerTick, (_) => setState(() {}))
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      key: TrackingKeys.timer,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          kTrackingStrings.elapsedLabel,
          style: textTheme.labelLarge?.copyWith(
            color: textSecondaryColor,
            letterSpacing: kTrackingDimensions.elapsedLabelLetterSpacing,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: kAppSpacing.spacingTiny),
        Text(
          formatElapsed(widget.activeDurationNow()),
          style: textTheme.displayLarge?.copyWith(
            color: widget.isMuted ? navInactiveColor : primaryColor,
            fontSize: kTrackingDimensions.timerFontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: kTrackingDimensions.timerLetterSpacing,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
