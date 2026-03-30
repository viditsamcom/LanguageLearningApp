import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/progress_repository.dart';
import '../../../domain/repositories/reward_repository.dart';
import 'reward_event.dart';
import 'reward_state.dart';

class RewardBloc extends Bloc<RewardEvent, RewardState> {
  final RewardRepository rewardRepository;
  final ProgressRepository progressRepository;

  RewardBloc({
    required this.rewardRepository,
    required this.progressRepository,
  }) : super(RewardInitial()) {
    on<RewardLoadRequested>(_onLoadRequested);
    on<RewardClaimRequested>(_onClaimRequested);
  }

  Future<void> _onLoadRequested(
    RewardLoadRequested event,
    Emitter<RewardState> emit,
  ) async {
    emit(RewardLoading());
    try {
      final reward = await rewardRepository.getRewardForLevel(event.levelId);
      if (reward == null) {
        emit(const RewardError('No rewards found for this level'));
        return;
      }
      final progress = await progressRepository.getProgress();
      emit(RewardLoaded(reward: reward, progress: progress));
    } catch (e) {
      emit(RewardError(e.toString()));
    }
  }

  Future<void> _onClaimRequested(
    RewardClaimRequested event,
    Emitter<RewardState> emit,
  ) async {
    final currentState = state;
    if (currentState is! RewardLoaded) return;

    await progressRepository.claimReward(event.rewardItemId, event.xp);
    final updatedProgress = await progressRepository.getProgress();

    emit(RewardLoaded(
      reward: currentState.reward,
      progress: updatedProgress,
      justClaimedId: event.rewardItemId,
    ));
  }
}
