import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../domain/entities/run_record.dart';
import '../constants/history_constants.dart';
import '../constants/history_keys.dart';
import '../controllers/run_detail_controller.dart';
import '../utils/format_run_date.dart';
import '../widgets/history_card_style.dart';
import '../widgets/history_message.dart';
import '../widgets/run_detail_stats.dart';
import '../widgets/run_map_placeholder.dart';
import '../widgets/run_pet_slot.dart';

/// Detalle de una carrera guardada. [sessionId] llega de la ruta tal cual: si
/// no existe o es inválido, muestra el motivo y la opción de volver.
class RunDetailScreen extends StatelessWidget {
  final String sessionId;
  final VoidCallback onBack;
  final RunPetBuilder? petBuilder;
  final RunDetailController Function()? controllerFactory;

  const RunDetailScreen({
    super.key,
    required this.sessionId,
    required this.onBack,
    this.petBuilder,
    this.controllerFactory,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RunDetailController>(
      create: (_) => _createController(),
      child: Scaffold(
        key: HistoryKeys.detailScreen,
        backgroundColor: surfaceBackgroundColor,
        appBar: AppBar(
          backgroundColor: surfaceBackgroundColor,
          foregroundColor: textPrimaryColor,
          elevation: 0,
          title: Text(kHistoryStrings.detailTitle),
          leading: BackButton(key: HistoryKeys.backButton, onPressed: onBack),
        ),
        body: SafeArea(
          child: _DetailContent(onBack: onBack, petBuilder: petBuilder),
        ),
      ),
    );
  }

  RunDetailController _createController() {
    final RunDetailController controller =
        controllerFactory?.call() ?? sl<RunDetailController>();

    Future<void>.microtask(() => controller.load(sessionId));
    return controller;
  }
}

class _DetailContent extends StatelessWidget {
  final VoidCallback onBack;
  final RunPetBuilder? petBuilder;

  const _DetailContent({required this.onBack, required this.petBuilder});

  @override
  Widget build(BuildContext context) {
    final RunDetailController controller = context.watch<RunDetailController>();
    final RunRecord? run = controller.data;
    final String? failureMessage = controller.failureMessage;

    if (run == null && failureMessage != null) {
      return HistoryMessage(
        key: HistoryKeys.detailError,
        message: failureMessage,
        actionLabel: kHistoryStrings.backLabel,
        actionKey: HistoryKeys.detailBackButton,
        onAction: onBack,
      );
    }
    if (run == null) {
      return const Center(
        key: HistoryKeys.detailLoading,
        child: CircularProgressIndicator(color: primaryColor),
      );
    }

    return _RunDetail(run: run, petBuilder: petBuilder);
  }
}

class _RunDetail extends StatelessWidget {
  static final TextStyle _elapsedStyle = TextStyle(
    fontSize: kHistoryDimensions.detailElapsedFontSize,
    fontWeight: FontWeight.w800,
    letterSpacing: kHistoryDimensions.elapsedLetterSpacing,
    color: primaryColor,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  static final TextStyle _activeLabelStyle = kHistoryLabelStyle.copyWith(
    letterSpacing: kHistoryDimensions.labelLetterSpacing,
  );
  static const TextStyle _dateStyle = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    color: textPrimaryColor,
  );

  final RunRecord run;
  final RunPetBuilder? petBuilder;

  const _RunDetail({required this.run, required this.petBuilder});

  @override
  Widget build(BuildContext context) {
    final AppUuid? petId = run.petId;
    final RunPetBuilder? petBuilder = this.petBuilder;
    final double sectionSpacing = kHistoryLayout.detailSectionSpacing;

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: kAppSpacing.screenHorizontalPadding,
        vertical: kAppSpacing.screenVerticalPadding,
      ),
      children: [
        Text(formatRunDate(run.startedAt.toLocal()), style: _dateStyle),
        SizedBox(height: kAppSpacing.spacingMicro),
        Text(
          formatRunTimeRange(
            start: run.startedAt.toLocal(),
            end: run.endedAt.toLocal(),
          ),
          style: kHistoryLabelStyle,
        ),
        SizedBox(height: sectionSpacing),
        Container(
          padding: kHistoryCardPadding,
          decoration: kHistoryCardDecoration,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kHistoryStrings.activeTimeLabel,
                      style: _activeLabelStyle,
                    ),
                    Text(
                      formatElapsed(run.activeDuration),
                      key: HistoryKeys.detailActiveTime,
                      style: _elapsedStyle,
                    ),
                  ],
                ),
              ),
              if (petId != null && petBuilder != null)
                petBuilder(context, petId),
            ],
          ),
        ),
        SizedBox(height: sectionSpacing),
        RunDetailStats(run: run),
        SizedBox(height: sectionSpacing),
        const RunMapPlaceholder(),
      ],
    );
  }
}
