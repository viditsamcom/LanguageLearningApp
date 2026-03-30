import '../../domain/entities/user_progress.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/local/progress_local_datasource.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  final ProgressLocalDatasource localDatasource;

  ProgressRepositoryImpl({required this.localDatasource});

  @override
  Future<UserProgress> getProgress() async {
    final data = localDatasource.getProgress();
    return UserProgress(
      completedLessonIds: Set<String>.from(data['completedLessonIds'] ?? <String>[]),
      lessonScores: Map<String, int>.from(data['lessonScores'] ?? <String, int>{}),
      totalXp: (data['totalXp'] ?? 0) as int,
      claimedRewardIds: Set<String>.from(data['claimedRewardIds'] ?? <String>[]),
    );
  }

  @override
  Future<void> completeLesson(String lessonId, int score) async {
    await localDatasource.saveCompletedLesson(lessonId, score);
  }

  @override
  Future<void> claimReward(String rewardId, int xp) async {
    await localDatasource.claimReward(rewardId, xp);
  }

  @override
  Future<void> resetProgress() async {
    await localDatasource.resetProgress();
  }
}
