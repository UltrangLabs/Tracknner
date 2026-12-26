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
  retryLabel: 'Reintentar',
  finishedTitle: 'Carrera finalizada',
  backLabel: 'Volver',
);

// How long each control must be held before it acts
const kTrackingHoldDurations = (
  pauseResume: Duration(milliseconds: 800),
  finish: Duration(seconds: 2),
  unlock: Duration(milliseconds: 800),
);

// Tracking screen dimensions
const kTrackingDimensions = (
  timerFontSize: 88.0,
  pauseButtonSize: 96.0,
  finishButtonHeight: 64.0,
  slideThumbSize: 56.0,
  unlockThreshold: 0.85,
);
