import '../entities/user_progress.dart';

abstract class ProgressRepository {
  Future<UserProgress> getProgress();
  Future<void> completeLesson(String lessonId, int score);
  Future<void> claimReward(String rewardId, int xp);
  Future<void> resetProgress();
}
