import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../companion/run_companion.dart';
import '../constants/tracking_constants.dart';
import '../constants/tracking_keys.dart';
import '../controllers/run_ready_controller.dart';
import '../widgets/run_error_banner.dart';
import '../widgets/run_timer.dart';

/// Pestaña «Carrera» en estado lista. Si encuentra una carrera en curso o
/// inicia una, llama a [onRunInProgress]: la navegación la decide `app/`.
/// [extraCards] va arriba (misión, racha) y [belowStartButton] debajo de
/// «Empezar», para información pequeña como las carreras de hoy.
class RunReadyScreen extends StatelessWidget {
  final VoidCallback onRunInProgress;
  final List<Widget> extraCards;
  final List<Widget> belowStartButton;
  final RunCompanionBuilder? companionBuilder;
  final RunReadyController Function()? controllerFactory;

  const RunReadyScreen({
    super.key,
    required this.onRunInProgress,
    this.extraCards = const [],
    this.belowStartButton = const [],
    this.companionBuilder,
    this.controllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RunReadyController>(
      create: (_) => _createController(),
      child: Scaffold(
        key: TrackingKeys.readyScreen,
        backgroundColor: surfaceBackgroundColor,
        body: SafeArea(
          child: _RunReadyBody(
            onRunInProgress: onRunInProgress,
            extraCards: extraCards,
            belowStartButton: belowStartButton,
            companionBuilder: companionBuilder,
          ),
        ),
      ),
    );
  }

  RunReadyController _createController() {
    final RunReadyController controller =
        controllerFactory?.call() ?? sl<RunReadyController>();

    Future<void>.microtask(controller.loadActiveSession);
    return controller;
  }
}

class _RunReadyBody extends StatefulWidget {
  final VoidCallback onRunInProgress;
  final List<Widget> extraCards;
  final List<Widget> belowStartButton;
  final RunCompanionBuilder? companionBuilder;

  const _RunReadyBody({
    required this.onRunInProgress,
    required this.extraCards,
    required this.belowStartButton,
    required this.companionBuilder,
  });

  @override
  State<_RunReadyBody> createState() => _RunReadyBodyState();
}

class _RunReadyBodyState extends State<_RunReadyBody> {
  // Evita entrar dos veces a la misma carrera en redibujados seguidos.
  bool _isEnteringRun = false;

  @override
  Widget build(BuildContext context) {
    final RunReadyController controller = context.watch<RunReadyController>();

    if (controller.data != null) {
      _enterRun(controller);
    }

    final String? errorMessage = controller.errorMessage;
    final bool isBusy = controller.isLoading;

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: kAppSpacing.screenHorizontalPadding,
              vertical: kAppSpacing.screenVerticalPadding,
            ),
            child: Column(
              children: [
                ...widget.extraCards,
                const Spacer(),
                const _ReadyTitle(),
                SizedBox(height: kAppSpacing.spacingCompact),
                ?widget.companionBuilder?.call(
                  context,
                  RunCompanionState.ready,
                ),
                SizedBox(height: kAppSpacing.spacingCompact),
                RunTimer(
                  activeDurationNow: () => Duration.zero,
                  isRunning: false,
                  isMuted: true,
                ),
                const Spacer(),
                if (errorMessage != null) ...[
                  RunErrorBanner(
                    message: errorMessage,
                    onRetry: isBusy ? null : controller.retry,
                  ),
                  SizedBox(height: kAppSpacing.spacingCompact),
                ],
                _StartButton(onPressed: isBusy ? null : controller.start),
                for (final Widget info in widget.belowStartButton) ...[
                  SizedBox(height: kAppSpacing.spacingCompact),
                  info,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _enterRun(RunReadyController controller) {
    if (_isEnteringRun) {
      return;
    }

    _isEnteringRun = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isEnteringRun = false;

      if (!mounted) {
        return;
      }

      controller.clearRunInProgress();
      widget.onRunInProgress();
    });
  }
}

class _ReadyTitle extends StatelessWidget {
  const _ReadyTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      kTrackingStrings.readyTitle,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: textPrimaryColor, fontWeight: FontWeight.w700),
    );
  }
}

class _StartButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const _StartButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: kTrackingDimensions.finishButtonHeight,
      child: FilledButton.icon(
        key: TrackingKeys.startButton,
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          disabledBackgroundColor: navInactiveColor,
          shape: const StadiumBorder(),
        ),
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(kTrackingStrings.startLabel),
      ),
    );
  }
}
