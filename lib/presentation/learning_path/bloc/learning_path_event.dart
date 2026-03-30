import 'package:equatable/equatable.dart';

abstract class LearningPathEvent extends Equatable {
  const LearningPathEvent();

  @override
  List<Object?> get props => [];
}

class LearningPathLoadRequested extends LearningPathEvent {}

class LearningPathRefreshRequested extends LearningPathEvent {}
