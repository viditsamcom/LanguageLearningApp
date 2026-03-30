import 'package:equatable/equatable.dart';
import '../../../domain/entities/reward.dart';
import '../../../domain/entities/user_progress.dart';

abstract class RewardState extends Equatable {
  const RewardState();

  @override
  List<Object?> get props => [];
}

class RewardInitial extends RewardState {}

class RewardLoading extends RewardState {}

class RewardLoaded extends RewardState {
  final LevelReward reward;
  final UserProgress progress;
  final String? justClaimedId;

  const RewardLoaded({
    required this.reward,
    required this.progress,
    this.justClaimedId,
  });

  @override
  List<Object?> get props => [reward, progress, justClaimedId];
}

class RewardError extends RewardState {
  final String message;

  const RewardError(this.message);

  @override
  List<Object?> get props => [message];
}
