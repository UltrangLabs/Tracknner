import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/widgets/reload_on_signal.dart';
import '../../domain/entities/run_record.dart';
import '../constants/history_constants.dart';
import '../constants/history_keys.dart';
import '../controllers/run_history_controller.dart';
import '../widgets/history_message.dart';
import '../widgets/run_history_card.dart';
import '../widgets/run_history_empty.dart';
import '../widgets/run_pet_slot.dart';

/// Pestaña «Historial». Abrir una carrera lo decide `app/` con [onOpenRun].
class RunHistoryScreen extends StatelessWidget {
  final ValueChanged<AppUuid> onOpenRun;
  final RunPetBuilder? petBuilder;
  final Listenable? refreshSignal;
  final RunHistoryController Function()? controllerFactory;

  const RunHistoryScreen({
    super.key,
    required this.onOpenRun,
    this.petBuilder,
    this.refreshSignal,
    this.controllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RunHistoryController>(
      create: (_) => _createController(),
      child: Scaffold(
        key: HistoryKeys.historyScreen,
        backgroundColor: surfaceBackgroundColor,
        body: SafeArea(
          child: Builder(
            builder: (context) => ReloadOnSignal(
              signal: refreshSignal,
              onSignal: context.read<RunHistoryController>().load,
              child: _HistoryBody(onOpenRun: onOpenRun, petBuilder: petBuilder),
            ),
          ),
        ),
      ),
    );
  }

  RunHistoryController _createController() {
    final RunHistoryController controller =
        controllerFactory?.call() ?? sl<RunHistoryController>();

    Future<void>.microtask(controller.load);
    return controller;
  }
}

class _HistoryBody extends StatelessWidget {
  static final TextStyle _titleStyle = TextStyle(
    fontSize: kHistoryLayout.titleFontSize,
    fontWeight: FontWeight.w800,
    color: textPrimaryColor,
  );

  final ValueChanged<AppUuid> onOpenRun;
  final RunPetBuilder? petBuilder;

  const _HistoryBody({required this.onOpenRun, required this.petBuilder});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            kAppSpacing.screenHorizontalPadding,
            kAppSpacing.screenVerticalPadding,
            kAppSpacing.screenHorizontalPadding,
            kAppSpacing.spacingTiny,
          ),
          child: Text(kHistoryStrings.title, style: _titleStyle),
        ),
        Expanded(
          child: _HistoryContent(onOpenRun: onOpenRun, petBuilder: petBuilder),
        ),
      ],
    );
  }
}

class _HistoryContent extends StatelessWidget {
  final ValueChanged<AppUuid> onOpenRun;
  final RunPetBuilder? petBuilder;

  const _HistoryContent({required this.onOpenRun, required this.petBuilder});

  @override
  Widget build(BuildContext context) {
    final RunHistoryController controller = context
        .watch<RunHistoryController>();
    final List<RunRecord>? runs = controller.data;
    final String? errorMessage = controller.errorMessage;

    if (runs == null && errorMessage != null) {
      return HistoryMessage(
        key: HistoryKeys.historyError,
        message: errorMessage,
        actionLabel: kHistoryStrings.retryLabel,
        actionKey: HistoryKeys.retryButton,
        onAction: controller.retry,
      );
    }
    if (runs == null) {
      return const Center(
        key: HistoryKeys.historyLoading,
        child: CircularProgressIndicator(color: primaryColor),
      );
    }
    if (runs.isEmpty) {
      return const RunHistoryEmpty();
    }

    return RefreshIndicator(
      color: primaryColor,
      onRefresh: controller.load,
      child: ListView.separated(
        key: HistoryKeys.historyList,
        padding: EdgeInsets.symmetric(
          horizontal: kAppSpacing.screenHorizontalPadding,
          vertical: kAppSpacing.spacingTiny,
        ),
        itemCount: runs.length,
        separatorBuilder: (_, _) =>
            SizedBox(height: kHistoryLayout.listSpacing),
        itemBuilder: (context, index) {
          final RunRecord run = runs[index];

          return RunHistoryCard(
            run: run,
            petBuilder: petBuilder,
            onTap: () => onOpenRun(run.id),
          );
        },
      ),
    );
  }
}
