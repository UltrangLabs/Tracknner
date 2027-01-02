// Tracking screen copy
const kTrackingStrings = (
  readyTitle: '¿Listo para correr?',
  startLabel: 'Empezar',
  runningStatus: 'Carrera en curso...',
  pausedStatus: 'En pausa',
  activeChip: 'Sesión activa',
  pausedChip: 'En pausa',
  elapsedLabel: 'TIEMPO TRANSCURRIDO',
  pauseLabel: 'Pausar',
  resumeLabel: 'Reanudar',
  finishLabel: 'Mantén presionado para Finalizar',
  slideToUnlockLabel: 'Mantén y desliza para desbloquear',
  slideNowLabel: 'Desliza para desbloquear',
  retryLabel: 'Reintentar',
  finishedTitle: 'Carrera finalizada',
  finishedSubtitle: 'Tu carrera quedó guardada',
  backLabel: 'Volver',
  holdHint: 'Mantén presionado',
  lockTooltip: 'Bloquear controles',
  retryHint: 'Vuelve a intentar la última acción',
);

// How long each control must be held before it acts
const kTrackingHoldDurations = (
  pauseResume: Duration(milliseconds: 800),
  finish: Duration(seconds: 2),
  unlock: Duration(milliseconds: 800),
  slideBack: Duration(milliseconds: 250),
);

// Tracking screen dimensions
const kTrackingDimensions = (
  timerFontSize: 88.0,
  pauseButtonSize: 96.0,
  finishButtonHeight: 64.0,
  slideThumbSize: 56.0,
  unlockThreshold: 0.85,
  holdRingWidth: 4.0,
  slideTrackHeight: 64.0,
  timerLetterSpacing: -2.0,
  elapsedLabelLetterSpacing: 2.0,
  chipRadius: 20.0,
  bannerRadius: 16.0,
  bannerBorderWidth: 1.0,
  finishedIconSize: 56.0,
  controlIconSize: 44.0,
);

// Refresh rate of the live timer
const kTrackingDurations = (timerTick: Duration(seconds: 1));

// Ongoing run notification
const kRunNotificationStrings = (
  runningTitle: 'Carrera en curso',
  runningBody: 'Toca para ver tu carrera',
  pausedTitle: 'En pausa',
);

String pausedNotificationBodyFor(String activeTime) =>
    'Tiempo activo $activeTime';
