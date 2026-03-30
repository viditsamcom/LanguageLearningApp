import '../entities/reward.dart';

abstract class RewardRepository {
  Future<LevelReward?> getRewardForLevel(String levelId);
  Future<List<LevelReward>> getAllRewards();
}
