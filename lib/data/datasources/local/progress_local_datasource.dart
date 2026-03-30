import 'package:hive/hive.dart';
import '../../../core/constants/app_constants.dart';

class ProgressLocalDatasource {
  late Box _progressBox;

  Future<void> init() async {
    _progressBox = await Hive.openBox(AppConstants.progressBoxName);
  }

  Map<String, dynamic> getProgress() {
    final rawCompleted = _progressBox.get('completedLessonIds');
    final rawScores = _progressBox.get('lessonScores');
    final rawClaimed = _progressBox.get('claimedRewardIds');

    return {
      'completedLessonIds': rawCompleted is List
          ? List<String>.from(rawCompleted)
          : <String>[],
      'lessonScores': rawScores is Map
          ? Map<String, int>.from(rawScores)
          : <String, int>{},
      'totalXp': _progressBox.get('totalXp', defaultValue: 0) as int,
      'claimedRewardIds': rawClaimed is List
          ? List<String>.from(rawClaimed)
          : <String>[],
    };
  }

  Future<void> saveCompletedLesson(String lessonId, int score) async {
    final rawCompleted = _progressBox.get('completedLessonIds');
    final completed = rawCompleted is List
        ? List<String>.from(rawCompleted)
        : <String>[];
    if (!completed.contains(lessonId)) {
      completed.add(lessonId);
      await _progressBox.put('completedLessonIds', completed);
    }

    final rawScores = _progressBox.get('lessonScores');
    final scores = rawScores is Map
        ? Map<String, int>.from(rawScores)
        : <String, int>{};
    scores[lessonId] = score;
    await _progressBox.put('lessonScores', scores);

    final rawXp = _progressBox.get('totalXp');
    final currentXp = rawXp is int ? rawXp : 0;
    await _progressBox.put('totalXp', currentXp + score);
  }

  Future<void> claimReward(String rewardId, int xp) async {
    final rawClaimed = _progressBox.get('claimedRewardIds');
    final claimed = rawClaimed is List
        ? List<String>.from(rawClaimed)
        : <String>[];
    if (!claimed.contains(rewardId)) {
      claimed.add(rewardId);
      await _progressBox.put('claimedRewardIds', claimed);

      final rawXp = _progressBox.get('totalXp');
      final currentXp = rawXp is int ? rawXp : 0;
      await _progressBox.put('totalXp', currentXp + xp);
    }
  }

  int get claimedRewardCount {
    final rawClaimed = _progressBox.get('claimedRewardIds');
    return rawClaimed is List ? rawClaimed.length : 0;
  }

  Future<void> resetProgress() async {
    await _progressBox.clear();
  }
}
