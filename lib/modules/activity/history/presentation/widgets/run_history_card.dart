import 'package:flutter/material.dart';

import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../domain/entities/run_record.dart';
import '../constants/history_constants.dart';
import '../utils/format_run_date.dart';
import 'history_card_style.dart';
import 'run_pet_slot.dart';

class RunHistoryCard extends StatelessWidget {
  static final TextStyle _elapsedStyle = TextStyle(
    fontSize: kHistoryDimensions.cardElapsedFontSize,
    fontWeight: FontWeight.w800,
    letterSpacing: kHistoryDimensions.elapsedLetterSpacing,
    color: textPrimaryColor,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  final RunRecord run;
  final RunPetBuilder? petBuilder;
  final VoidCallback onTap;

  const RunHistoryCard({
    super.key,
    required this.run,
    required this.onTap,
    this.petBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final AppUuid? petId = run.petId;
    final RunPetBuilder? petBuilder = this.petBuilder;

    return Semantics(
      button: true,
      child: Material(
        color: transparentColor,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.all(
            Radius.circular(kHistoryDimensions.cardRadius),
          ),
          child: Ink(
            padding: kHistoryCardPadding,
            decoration: kHistoryCardDecoration,
            child: Row(
              children: [
                Expanded(
                  child: _CardContent(run: run, style: _elapsedStyle),
                ),
                if (petId != null && petBuilder != null)
                  petBuilder(context, petId),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  final RunRecord run;
  final TextStyle style;

  const _CardContent({required this.run, required this.style});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(formatRunDate(run.startedAt.toLocal()), style: kHistoryLabelStyle),
        SizedBox(height: kAppSpacing.spacingMicro),
        Text(formatElapsed(run.activeDuration), style: style),
        SizedBox(height: kAppSpacing.spacingTiny),
        Row(
          children: [
            _InlineStat(
              icon: Icons.monetization_on_rounded,
              value: coinsValueFor(run.earnedCoins),
            ),
            SizedBox(width: kAppSpacing.spacingCompact),
            _InlineStat(
              icon: Icons.straighten_rounded,
              value: kHistoryStrings.noGpsValue,
            ),
          ],
        ),
      ],
    );
  }
}

class _InlineStat extends StatelessWidget {
  final IconData icon;
  final String value;

  const _InlineStat({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: kHistoryDimensions.statIconSize, color: primaryColor),
        SizedBox(width: kAppSpacing.spacingMicro),
        Text(value, style: kHistoryValueStyle),
      ],
    );
  }
}
