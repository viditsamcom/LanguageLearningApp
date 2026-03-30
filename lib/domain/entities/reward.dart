import 'package:equatable/equatable.dart';

class RewardItem extends Equatable {
  final String id;
  final String name;
  final int xp;

  const RewardItem({
    required this.id,
    required this.name,
    required this.xp,
  });

  @override
  List<Object?> get props => [id, name, xp];
}

class LevelReward extends Equatable {
  final String id;
  final String levelId;
  final List<RewardItem> items;

  const LevelReward({
    required this.id,
    required this.levelId,
    required this.items,
  });

  @override
  List<Object?> get props => [id, levelId, items];
}
