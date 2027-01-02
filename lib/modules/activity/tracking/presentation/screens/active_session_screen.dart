import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/entities/run_session.dart';
import '../../domain/entities/run_session_state.dart';
import '../companion/run_companion.dart';
import '../constants/tracking_keys.dart';
import '../controllers/active_session_controller.dart';
import '../widgets/run_error_banner.dart';
import '../widgets/run_finished_view.dart';
import '../widgets/run_status_chip.dart';
import '../widgets/run_timer.dart';
import '../widgets/session_controls.dart';
import '../widgets/session_top_bar.dart';

/// Carrera en curso. Atrás no sale mientras se corre; al terminar avisa con
/// [onRunFinished], y [onExit] vuelve a la pestaña (lo decide `app/`).
class ActiveSessionScreen extends StatelessWidget {
  final ValueChanged<RunSession> onRunFinished;
  final VoidCallback onExit;
  final List<Widget> extraCards;
  final RunCompanionBuilder? companionBuilder;
  final ActiveSessionController Function()? controllerFactory;

  const ActiveSessionScreen({
    super.key,
    required this.onRunFinished,
    required this.onExit,
    this.extraCards = const [],
    this.companionBuilder,
    this.controllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ActiveSessionController>(
      create: (_) => _createController(),
      child: Scaffold(
        key: TrackingKeys.sessionScreen,
        backgroundColor: surfaceBackgroundColor,
        body: SafeArea(
          child: _ActiveSessionBody(
            onRunFinished: onRunFinished,
            onExit: onExit,
            extraCards: extraCards,
            companionBuilder: companionBuilder,
          ),
        ),
      ),
    );
  }

  ActiveSessionController _createController() {
    final ActiveSessionController controller =
        controllerFactory?.call() ?? sl<ActiveSessionController>();

    Future<void>.microtask(controller.load);
    return controller;
  }
}

class _ActiveSessionBody extends StatefulWidget {
  final ValueChanged<RunSession> onRunFinished;
  final VoidCallback onExit;
  final List<Widget> extraCards;
  final RunCompanionBuilder? companionBuilder;

  const _ActiveSessionBody({
    required this.onRunFinished,
    required this.onExit,
    required this.extraCards,
    required this.companionBuilder,
  });

  @override
  State<_ActiveSessionBody> createState() => _ActiveSessionBodyState();
}

class _ActiveSessionBodyState extends State<_ActiveSessionBody> {
  // Cada aviso a `app/` se da una sola vez, aunque la vista se redibuje.
  bool _hasReportedFinish = false;
  bool _hasExited = false;

  @override
  Widget build(BuildContext context) {
    final ActiveSessionController controller = context
        .watch<ActiveSessionController>();
    final SessionView? view = controller.data;

    // Una carrera recién terminada ya no está en curso, pero no hay que salir:
    // `app/` decide a dónde ir con [onRunFinished].
    if (controller.hasNoActiveRun && !_hasReportedFinish) {
      _exitOnce();
    }

    if (view case FinishedView(:final run)) {
      _reportFinishOnce(run);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _onBackPressed(view),
      child: switch (view) {
        ActiveView(:final session) => _RunningContent(
          session: session,
          controller: controller,
          extraCards: widget.extraCards,
          companionBuilder: widget.companionBuilder,
        ),
        FinishedView(:final run) => _FinishedContent(
          run: run,
          onBack: _exitOnce,
          companionBuilder: widget.companionBuilder,
        ),
        null => _LoadingOrError(controller: controller),
      },
    );
  }

  void _onBackPressed(SessionView? view) {
    if (view is FinishedView) {
      _exitOnce();
    }
  }

  void _reportFinishOnce(RunSession run) {
    if (_hasReportedFinish) {
      return;
    }

    _hasReportedFinish = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onRunFinished(run);
      }
    });
  }

  void _exitOnce() {
    if (_hasExited) {
      return;
    }

    _hasExited = true;
    // Al terminar, `app/` ya pudo navegar fuera de la sesión: sin montar no
    // hay a dónde volver.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onExit();
      }
    });
  }
}

class _RunningContent extends StatelessWidget {
  final ActiveRunSession session;
  final ActiveSessionController controller;
  final List<Widget> extraCards;
  final RunCompanionBuilder? companionBuilder;

  const _RunningContent({
    required this.session,
    required this.controller,
    required this.extraCards,
    required this.companionBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPaused = session.state is PausedState;
    final String? errorMessage = controller.errorMessage;
    final bool isEnabled = !controller.isLoading;

    return _ScreenLayout(
      children: [
        SessionTopBar(
          isPaused: isPaused,
          isLocked: controller.isLocked,
          onLock: controller.lock,
        ),
        SizedBox(height: kAppSpacing.spacingCompact),
        ...extraCards,
        const Spacer(),
        RunStatusLine(isPaused: isPaused),
        SizedBox(height: kAppSpacing.spacingCompact),
        ?companionBuilder?.call(
          context,
          isPaused ? RunCompanionState.paused : RunCompanionState.running,
        ),
        SizedBox(height: kAppSpacing.spacingCompact),
        RunTimer(
          activeDurationNow: controller.activeDurationNow,
          isRunning: !isPaused,
        ),
        const Spacer(),
        SessionControls(
          isPaused: isPaused,
          isLocked: controller.isLocked,
          isEnabled: isEnabled,
          onPause: controller.pause,
          onResume: controller.resume,
          onFinish: controller.finish,
          onUnlock: controller.unlock,
          errorBanner: errorMessage == null
              ? null
              : RunErrorBanner(
                  message: errorMessage,
                  onRetry: isEnabled ? controller.retry : null,
                ),
        ),
      ],
    );
  }
}

class _ScreenLayout extends StatelessWidget {
  final List<Widget> children;

  const _ScreenLayout({required this.children});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: kAppSpacing.screenHorizontalPadding,
              vertical: kAppSpacing.screenVerticalPadding,
            ),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }
}

class _FinishedContent extends StatelessWidget {
  final RunSession run;
  final VoidCallback onBack;
  final RunCompanionBuilder? companionBuilder;

  const _FinishedContent({
    required this.run,
    required this.onBack,
    required this.companionBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return _ScreenLayout(
      children: [
        const Spacer(),
        ?companionBuilder?.call(context, RunCompanionState.finished),
        SizedBox(height: kAppSpacing.spacingCompact),
        RunFinishedView(run: run, onBack: onBack),
        const Spacer(),
      ],
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  final ActiveSessionController controller;

  const _LoadingOrError({required this.controller});

  @override
  Widget build(BuildContext context) {
    final String? errorMessage = controller.errorMessage;

    if (errorMessage == null) {
      return const Center(
        child: CircularProgressIndicator(color: primaryColor),
      );
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(kAppSpacing.screenHorizontalPadding),
        child: RunErrorBanner(
          message: errorMessage,
          onRetry: controller.isLoading ? null : controller.retry,
        ),
      ),
    );
  }
}
