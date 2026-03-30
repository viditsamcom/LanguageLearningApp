import 'package:equatable/equatable.dart';

class UserProgress extends Equatable {
  final Set<String> completedLessonIds;
  final Map<String, int> lessonScores;
  final int totalXp;
  final Set<String> claimedRewardIds;

  const UserProgress({
    this.completedLessonIds = const {},
    this.lessonScores = const {},
    this.totalXp = 0,
    this.claimedRewardIds = const {},
  });

  UserProgress copyWith({
    Set<String>? completedLessonIds,
    Map<String, int>? lessonScores,
    int? totalXp,
    Set<String>? claimedRewardIds,
  }) {
    return UserProgress(
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      lessonScores: lessonScores ?? this.lessonScores,
      totalXp: totalXp ?? this.totalXp,
      claimedRewardIds: claimedRewardIds ?? this.claimedRewardIds,
    );
  }

  bool isLessonCompleted(String lessonId) => completedLessonIds.contains(lessonId);
  bool isRewardClaimed(String rewardId) => claimedRewardIds.contains(rewardId);

  @override
  List<Object?> get props => [completedLessonIds, lessonScores, totalXp, claimedRewardIds];
}
