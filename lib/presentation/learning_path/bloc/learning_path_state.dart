import 'package:equatable/equatable.dart';
import '../../../domain/entities/level.dart';
import '../../../domain/entities/user_progress.dart';

abstract class LearningPathState extends Equatable {
  const LearningPathState();

  @override
  List<Object?> get props => [];
}

class LearningPathInitial extends LearningPathState {}

class LearningPathLoading extends LearningPathState {}

class LearningPathLoaded extends LearningPathState {
  final List<Level> levels;
  final UserProgress progress;

  const LearningPathLoaded({
    required this.levels,
    required this.progress,
  });

  @override
  List<Object?> get props => [levels, progress];
}

class LearningPathError extends LearningPathState {
  final String message;

  const LearningPathError(this.message);

  @override
  List<Object?> get props => [message];
}
