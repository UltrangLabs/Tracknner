import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import 'history_card_style.dart';

/// Un mensaje seguro para el usuario con una acción (reintentar o volver).
class HistoryMessage extends StatelessWidget {
  final String message;
  final String actionLabel;
  final Key actionKey;
  final VoidCallback onAction;

  const HistoryMessage({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.actionKey,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(kAppSpacing.spacingMedium),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: kHistoryValueStyle,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: kAppSpacing.spacingCompact),
            FilledButton(
              key: actionKey,
              style: FilledButton.styleFrom(backgroundColor: primaryColor),
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
