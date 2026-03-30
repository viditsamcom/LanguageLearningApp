import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/reward.dart';
import '../../domain/repositories/reward_repository.dart';

class RewardRepositoryImpl implements RewardRepository {
  List<LevelReward>? _cachedRewards;

  @override
  Future<List<LevelReward>> getAllRewards() async {
    if (_cachedRewards != null) return _cachedRewards!;

    final jsonString = await rootBundle.loadString(AppConstants.seedDataPath);
    final data = json.decode(jsonString) as Map<String, dynamic>;
    final rewardsList = data['rewards'] as List?;

    if (rewardsList == null) {
      _cachedRewards = [];
      return _cachedRewards!;
    }

    _cachedRewards = rewardsList.map((r) {
      final map = Map<String, dynamic>.from(r as Map);
      final items = (map['items'] as List).map((item) {
        final itemMap = Map<String, dynamic>.from(item as Map);
        return RewardItem(
          id: itemMap['id'] as String,
          name: itemMap['name'] as String,
          xp: itemMap['xp'] as int,
        );
      }).toList();

      return LevelReward(
        id: map['id'] as String,
        levelId: map['levelId'] as String,
        items: items,
      );
    }).toList();

    return _cachedRewards!;
  }

  @override
  Future<LevelReward?> getRewardForLevel(String levelId) async {
    final all = await getAllRewards();
    try {
      return all.firstWhere((r) => r.levelId == levelId);
    } catch (_) {
      return null;
    }
  }
}
