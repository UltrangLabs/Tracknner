/// Monedas que corresponden a una carrera, antes de guardarlas.
class RunRewardBreakdown {
  final int rewardedActiveSeconds;
  final int timeCoins;
  final int missionCoins;
  final int bonusCoins;
  final int grantedCoins;
  final bool missionAccomplished;

  const RunRewardBreakdown({
    required this.rewardedActiveSeconds,
    required this.timeCoins,
    required this.missionCoins,
    required this.bonusCoins,
    required this.grantedCoins,
    required this.missionAccomplished,
  });

  int get earnedBeforeDailyCap => timeCoins + missionCoins + bonusCoins;

  bool get reachedDailyCap => grantedCoins < earnedBeforeDailyCap;
}
