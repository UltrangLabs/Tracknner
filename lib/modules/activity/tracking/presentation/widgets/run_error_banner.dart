import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/tracking_constants.dart';
import '../constants/tracking_keys.dart';

/// Aviso fijo con el mensaje seguro y «Reintentar». No es un SnackBar: queda
/// en pantalla hasta que el reintento sale bien.
class RunErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const RunErrorBanner({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: TrackingKeys.errorBanner,
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(kTrackingDimensions.bannerRadius),
        border: Border.all(
          color: inputErrorColor,
          width: kTrackingDimensions.bannerBorderWidth,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(kAppSpacing.spacingWideGap),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: inputErrorColor),
            SizedBox(width: kAppSpacing.spacingGap),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: textPrimaryColor),
              ),
            ),
            TextButton(
              key: TrackingKeys.retryButton,
              onPressed: onRetry,
              child: Semantics(
                hint: kTrackingStrings.retryHint,
                child: Text(kTrackingStrings.retryLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
