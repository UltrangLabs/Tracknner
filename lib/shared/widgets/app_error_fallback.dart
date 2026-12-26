import 'package:flutter/material.dart';

import '../../core/domain/errors/user_error_messages.dart';
import '../constants/error_fallback_constants.dart';
import '../constants/shared_keys.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Mensaje de error seguro que reemplaza a un widget que falló (en lugar de
/// la pantalla roja o gris) o a una pantalla que no pudo cargar. Nunca
/// muestra el detalle del error: ese va solo al log.
class AppErrorFallback extends StatelessWidget {
  static const TextStyle _messageStyle = TextStyle(color: inputErrorColor);
  static final EdgeInsets _padding = EdgeInsets.all(kAppSpacing.spacingDefault);

  /// Sin [message] se usa el mensaje genérico de error inesperado.
  final String? message;
  final VoidCallback? onRetry;

  const AppErrorFallback({super.key, this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      key: SharedKeys.errorFallback,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: kErrorFallbackDimensions.maxWidth,
        ),
        child: Padding(
          padding: _padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: kErrorFallbackDimensions.iconSize,
                color: inputErrorColor,
              ),
              SizedBox(height: kAppSpacing.spacingGap),
              Text(
                message ?? kUserErrorMessages.unexpected,
                style: _messageStyle,
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                SizedBox(height: kAppSpacing.spacingCompact),
                ElevatedButton(
                  key: SharedKeys.errorRetryButton,
                  onPressed: onRetry,
                  child: Text(kErrorFallbackStrings.retry),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
