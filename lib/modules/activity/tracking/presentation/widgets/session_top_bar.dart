import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_theme.dart';
import '../constants/tracking_constants.dart';
import '../constants/tracking_keys.dart';
import 'run_status_chip.dart';

/// Candado para bloquear los controles y chip de estado de la carrera. Con
/// los controles bloqueados, el candado no responde: se desbloquea deslizando.
class SessionTopBar extends StatelessWidget {
  final bool isPaused;
  final bool isLocked;
  final VoidCallback onLock;

  const SessionTopBar({
    super.key,
    required this.isPaused,
    required this.isLocked,
    required this.onLock,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          key: TrackingKeys.lockButton,
          onPressed: isLocked ? null : onLock,
          tooltip: kTrackingStrings.lockTooltip,
          icon: Icon(
            isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
            color: isLocked ? primaryColor : textSecondaryColor,
          ),
        ),
        const Spacer(),
        RunStatusChip(isPaused: isPaused),
      ],
    );
  }
}
