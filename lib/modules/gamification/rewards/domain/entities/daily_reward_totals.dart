/// Lo ya premiado a un usuario en un día local, para los límites diarios.
class DailyRewardTotals {
  final int rewardedActiveSeconds;
  final int grantedCoins;

  const DailyRewardTotals({
    required this.rewardedActiveSeconds,
    required this.grantedCoins,
  });

  static const DailyRewardTotals none = DailyRewardTotals(
    rewardedActiveSeconds: 0,
    grantedCoins: 0,
  );
}
