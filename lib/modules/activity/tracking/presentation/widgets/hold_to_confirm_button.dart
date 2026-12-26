import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../shared/theme/app_theme.dart';
import '../constants/tracking_constants.dart';

enum HoldButtonShape { circle, pill }

/// Confirma solo si se mantiene presionado durante [holdDuration]. Con
/// [onConfirmed] en `null` queda desactivado.
class HoldToConfirmButton extends StatefulWidget {
  final Duration holdDuration;
  final VoidCallback? onConfirmed;
  final HoldButtonShape shape;
  final Color color;
  final Color fillColor;
  final String semanticLabel;
  final Widget child;

  const HoldToConfirmButton({
    super.key,
    required this.holdDuration,
    required this.onConfirmed,
    required this.shape,
    required this.color,
    required this.fillColor,
    required this.semanticLabel,
    required this.child,
  });

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: widget.holdDuration,
  )..addStatusListener(_onProgressStatus);

  bool get _isEnabled => widget.onConfirmed != null;

  @override
  void didUpdateWidget(HoldToConfirmButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _progress.duration = widget.holdDuration;

    if (!_isEnabled) {
      _progress.value = 0;
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _onProgressStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }

    _progress.value = 0;
    _confirm();
  }

  /// Al final: confirmar puede quitar este botón de la pantalla.
  void _confirm() {
    final VoidCallback? onConfirmed = widget.onConfirmed;

    if (onConfirmed != null) {
      HapticFeedback.mediumImpact();
      onConfirmed();
    }
  }

  void _startHold() {
    if (_isEnabled) {
      _progress.forward(from: 0);
    }
  }

  void _cancelHold() {
    if (_progress.isAnimating) {
      _progress.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color color = _isEnabled ? widget.color : navInactiveColor;

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.semanticLabel,
      hint: kTrackingStrings.holdHint,
      // Con TalkBack no se puede mantener presionado: su acción confirma.
      onTap: _isEnabled ? _confirm : null,
      child: GestureDetector(
        onTapDown: (_) => _startHold(),
        onTapUp: (_) => _cancelHold(),
        onTapCancel: _cancelHold,
        child: AnimatedBuilder(
          animation: _progress,
          builder: (context, child) => switch (widget.shape) {
            HoldButtonShape.circle => _CircleHold(
              progress: _progress.value,
              color: color,
              fillColor: widget.fillColor,
              child: child!,
            ),
            HoldButtonShape.pill => _PillHold(
              progress: _progress.value,
              color: color,
              fillColor: widget.fillColor,
              child: child!,
            ),
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _CircleHold extends StatelessWidget {
  final double progress;
  final Color color;
  final Color fillColor;
  final Widget child;

  const _CircleHold({
    required this.progress,
    required this.color,
    required this.fillColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final double size = kTrackingDimensions.pauseButtonSize;

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: SizedBox.square(dimension: size),
          ),
          SizedBox.square(
            dimension: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: kTrackingDimensions.holdRingWidth,
              color: fillColor,
              backgroundColor: transparentColor,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _PillHold extends StatelessWidget {
  final double progress;
  final Color color;
  final Color fillColor;
  final Widget child;

  const _PillHold({
    required this.progress,
    required this.color,
    required this.fillColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final double height = kTrackingDimensions.finishButtonHeight;
    final BorderRadius radius = BorderRadius.circular(height / 2);

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ColoredBox(color: color, child: const SizedBox.expand()),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress,
                heightFactor: 1,
                child: ColoredBox(color: fillColor),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
