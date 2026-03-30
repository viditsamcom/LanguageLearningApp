import 'package:equatable/equatable.dart';

abstract class LessonEvent extends Equatable {
  const LessonEvent();

  @override
  List<Object?> get props => [];
}

class LessonStarted extends LessonEvent {
  final String lessonId;

  const LessonStarted(this.lessonId);

  @override
  List<Object?> get props => [lessonId];
}

class TranslateAnswerSubmitted extends LessonEvent {
  final String selectedAnswer;

  const TranslateAnswerSubmitted(this.selectedAnswer);

  @override
  List<Object?> get props => [selectedAnswer];
}

class SpeechResultReceived extends LessonEvent {
  final String recognizedText;

  const SpeechResultReceived(this.recognizedText);

  @override
  List<Object?> get props => [recognizedText];
}

class NextExerciseRequested extends LessonEvent {}

class LessonCompleted extends LessonEvent {}
