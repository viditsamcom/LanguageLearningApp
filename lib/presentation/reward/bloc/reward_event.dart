import 'package:equatable/equatable.dart';

abstract class RewardEvent extends Equatable {
  const RewardEvent();

  @override
  List<Object?> get props => [];
}

class RewardLoadRequested extends RewardEvent {
  final String levelId;

  const RewardLoadRequested(this.levelId);

  @override
  List<Object?> get props => [levelId];
}

class RewardClaimRequested extends RewardEvent {
  final String rewardItemId;
  final int xp;

  const RewardClaimRequested({required this.rewardItemId, required this.xp});

  @override
  List<Object?> get props => [rewardItemId, xp];
}
