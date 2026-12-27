import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/injection_container.dart';
import '../../../modules/gamification/gamification_module.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../constants/run_closing_constants.dart';
import '../controllers/run_closing_controller.dart';
import '../run_closing_result.dart';

/// Resumen de la carrera [sessionId]: la cierra si hace falta (paga sus
/// monedas una sola vez) y muestra [RunSummaryScreen]. [onClosed] avisa
/// cuando la carrera quedó cerrada, para que las pestañas recarguen.
class RunClosingScreen extends StatelessWidget {
  final String sessionId;
  final VoidCallback onExit;
  final VoidCallback? onBack;
  final VoidCallback? onClosed;
  final Widget? companion;
  final RunClosingController Function()? controllerFactory;

  const RunClosingScreen({
    super.key,
    required this.sessionId,
    required this.onExit,
    this.onBack,
    this.onClosed,
    this.companion,
    this.controllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RunClosingController>(
      create: (_) => _createController(),
      child: _RunClosingBody(
        onExit: onExit,
        onBack: onBack,
        companion: companion,
      ),
    );
  }

  RunClosingController _createController() {
    final RunClosingController controller =
        controllerFactory?.call() ?? sl<RunClosingController>();

    var hasReportedClose = false;
    controller.addListener(() {
      if (!hasReportedClose && controller.data != null) {
        hasReportedClose = true;
        onClosed?.call();
      }
    });

    Future<void>.microtask(() => controller.load(sessionId));
    return controller;
  }
}

class _RunClosingBody extends StatelessWidget {
  final VoidCallback onExit;
  final VoidCallback? onBack;
  final Widget? companion;

  const _RunClosingBody({
    required this.onExit,
    required this.onBack,
    required this.companion,
  });

  @override
  Widget build(BuildContext context) {
    final RunClosingController controller = context
        .watch<RunClosingController>();
    final RunClosingResult? result = controller.data;

    if (result != null) {
      return RunSummaryScreen(
        reward: result.reward,
        mission: result.mission,
        activeDuration: result.activeDuration,
        onExit: onExit,
        onBack: onBack,
        companion: companion,
      );
    }

    return Scaffold(
      backgroundColor: surfaceBackgroundColor,
      body: SafeArea(
        child: switch (controller.failureMessage) {
          final String message => _ClosingError(
            message: message,
            onRetry: controller.retry,
            onExit: onExit,
          ),
          null => const _ClosingLoading(),
        },
      ),
    );
  }
}

class _ClosingLoading extends StatelessWidget {
  const _ClosingLoading();

  @override
  Widget build(BuildContext context) {
    return Center(
      key: RunClosingKeys.loading,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: primaryColor),
          SizedBox(height: kAppSpacing.spacingCompact),
          Text(
            kRunClosingStrings.loading,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: textSecondaryColor),
          ),
        ],
      ),
    );
  }
}

class _ClosingError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const _ClosingError({
    required this.message,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      key: RunClosingKeys.error,
      child: Padding(
        padding: EdgeInsets.all(kAppSpacing.spacingMedium),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: textPrimaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: kAppSpacing.spacingCompact),
            FilledButton(
              key: RunClosingKeys.retryButton,
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: primaryColor),
              child: Text(kRunClosingStrings.retryLabel),
            ),
            SizedBox(height: kAppSpacing.spacingTiny),
            TextButton(
              key: RunClosingKeys.exitButton,
              onPressed: onExit,
              child: Text(
                kRunClosingStrings.exitLabel,
                style: const TextStyle(color: primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
