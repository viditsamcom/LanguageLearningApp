import 'package:equatable/equatable.dart';
import '../../../domain/entities/lesson.dart';

abstract class LessonState extends Equatable {
  const LessonState();

  @override
  List<Object?> get props => [];
}

class LessonInitial extends LessonState {}

class LessonLoading extends LessonState {}

class LessonInProgress extends LessonState {
  final Lesson lesson;
  final int currentExerciseIndex;
  final int correctCount;
  final bool? lastAnswerCorrect;
  final String? lastCorrectAnswer;

  const LessonInProgress({
    required this.lesson,
    required this.currentExerciseIndex,
    this.correctCount = 0,
    this.lastAnswerCorrect,
    this.lastCorrectAnswer,
  });

  double get progressFraction =>
      lesson.exercises.isEmpty ? 0 : currentExerciseIndex / lesson.exercises.length;

  bool get isShowingResult => lastAnswerCorrect != null;

  @override
  List<Object?> get props => [
        lesson,
        currentExerciseIndex,
        correctCount,
        lastAnswerCorrect,
        lastCorrectAnswer,
      ];
}

class LessonComplete extends LessonState {
  final String lessonId;
  final String levelId;
  final int correctCount;
  final int totalCount;
  final int xpEarned;
  final bool passed;

  const LessonComplete({
    required this.lessonId,
    required this.levelId,
    required this.correctCount,
    required this.totalCount,
    required this.xpEarned,
    required this.passed,
  });

  @override
  List<Object?> get props => [lessonId, levelId, correctCount, totalCount, xpEarned, passed];
}

class LessonError extends LessonState {
  final String message;

  const LessonError(this.message);

  @override
  List<Object?> get props => [message];
}
