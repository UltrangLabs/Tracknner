import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/tracking_constants.dart';
import '../constants/tracking_keys.dart';

/// Desbloquea en dos fases: mantener el pulgar presionado y quieto durante
/// [holdDuration], y luego deslizarlo hasta el final del riel sin levantar
/// el dedo.
class SlideToUnlock extends StatefulWidget {
  final Duration holdDuration;
  final VoidCallback onUnlocked;

  const SlideToUnlock({
    super.key,
    required this.holdDuration,
    required this.onUnlocked,
  });

  @override
  State<SlideToUnlock> createState() => _SlideToUnlockState();
}

class _SlideToUnlockState extends State<SlideToUnlock>
    with TickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: widget.holdDuration,
  )..addStatusListener(_onHoldStatus);

  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: kTrackingHoldDurations.slideBack,
  );

  bool _isArmed = false;
  double _travel = 0;

  @override
  void didUpdateWidget(SlideToUnlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _hold.duration = widget.holdDuration;
  }

  @override
  void dispose() {
    _hold.dispose();
    _slide.dispose();
    super.dispose();
  }

  void _onHoldStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      HapticFeedback.selectionClick();
      setState(() => _isArmed = true);
    }
  }

  void _startHold() {
    if (!_isArmed) {
      _hold.forward(from: 0);
    }
  }

  /// El dedo se levantó sin deslizar: hay que volver a mantenerlo presionado.
  void _liftFinger() {
    if (_isArmed) {
      _reset();
    } else {
      _hold.reverse();
    }
  }

  /// El arrastre tomó el gesto. Si aún no estaba habilitado, se cancela la
  /// cuenta: mover el dedo no cuenta como mantenerlo presionado.
  void _yieldToDrag() {
    if (!_isArmed) {
      _hold.reverse();
    }
  }

  void _dragThumb(DragUpdateDetails details) {
    if (_isArmed && _travel > 0) {
      _slide.value += details.primaryDelta! / _travel;
    }
  }

  void _releaseThumb() {
    if (!_isArmed) {
      return;
    }

    final bool reachedEnd = _slide.value >= kTrackingDimensions.unlockThreshold;
    _reset();

    // Al final: desbloquear puede quitar este widget de la pantalla.
    if (reachedEnd) {
      HapticFeedback.mediumImpact();
      widget.onUnlocked();
    }
  }

  void _reset() {
    _slide.reverse();
    _hold.value = 0;
    setState(() => _isArmed = false);
  }

  @override
  Widget build(BuildContext context) {
    final double thumbSize = kTrackingDimensions.slideThumbSize;
    final double trackHeight = kTrackingDimensions.slideTrackHeight;

    return LayoutBuilder(
      builder: (context, constraints) {
        _travel = constraints.maxWidth - trackHeight;

        return SizedBox(
          key: TrackingKeys.slideToUnlock,
          height: trackHeight,
          width: constraints.maxWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: progressBarBackgroundColor,
              borderRadius: BorderRadius.circular(trackHeight / 2),
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                _SlideLabel(isArmed: _isArmed),
                AnimatedBuilder(
                  animation: _slide,
                  builder: (context, child) => Positioned(
                    left:
                        (trackHeight - thumbSize) / 2 + _slide.value * _travel,
                    child: child!,
                  ),
                  child: GestureDetector(
                    key: TrackingKeys.slideToUnlockThumb,
                    onTapDown: (_) => _startHold(),
                    onTapUp: (_) => _liftFinger(),
                    onTapCancel: _yieldToDrag,
                    onHorizontalDragUpdate: _dragThumb,
                    onHorizontalDragEnd: (_) => _releaseThumb(),
                    onHorizontalDragCancel: _releaseThumb,
                    child: AnimatedBuilder(
                      animation: _hold,
                      builder: (context, _) =>
                          _Thumb(holdProgress: _hold.value, isArmed: _isArmed),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SlideLabel extends StatelessWidget {
  final bool isArmed;

  const _SlideLabel({required this.isArmed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(left: kTrackingDimensions.slideTrackHeight),
        child: Text(
          isArmed
              ? kTrackingStrings.slideNowLabel
              : kTrackingStrings.slideToUnlockLabel,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: textSecondaryColor),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final double holdProgress;
  final bool isArmed;

  const _Thumb({required this.holdProgress, required this.isArmed});

  @override
  Widget build(BuildContext context) {
    final double size = kTrackingDimensions.slideThumbSize;

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: isArmed ? primaryColor : runControlColor,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(dimension: size),
          ),
          SizedBox.square(
            dimension: size - kAppSpacing.spacingMicro,
            child: CircularProgressIndicator(
              value: isArmed ? 1 : holdProgress,
              strokeWidth: kTrackingDimensions.holdRingWidth,
              color: primaryColor,
              backgroundColor: transparentColor,
            ),
          ),
          Icon(
            isArmed ? Icons.arrow_forward_rounded : Icons.lock_rounded,
            color: whiteColor,
          ),
        ],
      ),
    );
  }
}
