// Captions under the pet that runs with the user
String readyCaptionFor(String petName) => '¡Vamos, $petName!';
String runningCaptionFor(String petName) => '$petName corre contigo';
String pausedCaptionFor(String petName) => '$petName te espera';
const String kFinishedCaption = '¡Lo lograron!';

// Size and motion of the pet during the run
const kRunCompanionDimensions = (
  avatarSize: 120.0,
  bounceHeight: 6.0,
  celebrationJumpHeight: 18.0,
  pausedOpacity: 0.6,
);

const kRunCompanionDurations = (
  bounce: Duration(milliseconds: 350),
  celebration: Duration(milliseconds: 600),
);
