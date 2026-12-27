import '../../../../../core/domain/types/app_uuid.dart';
import 'run_reward_breakdown.dart';

/// La recompensa acreditada por una carrera, una por [sessionId].
class RunReward {
  final AppUuid id;
  final AppUuid sessionId;
  final AppUuid userId;
  final String rewardDate;
  final DateTime rewardedAt;
  final RunRewardBreakdown breakdown;

  const RunReward({
    required this.id,
    required this.sessionId,
    required this.userId,
    required this.rewardDate,
    required this.rewardedAt,
    required this.breakdown,
  });
}
