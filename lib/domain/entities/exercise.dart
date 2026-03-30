import 'package:equatable/equatable.dart';

enum ExerciseType { translate, readAloud, fillBlank, chatComplete }

sealed class Exercise extends Equatable {
  final String id;
  final ExerciseType type;
  final String prompt;

  const Exercise({
    required this.id,
    required this.type,
    required this.prompt,
  });
}

class TranslateExercise extends Exercise {
  final String correctAnswer;
  final List<String> options;

  const TranslateExercise({
    required super.id,
    required super.prompt,
    required this.correctAnswer,
    required this.options,
  }) : super(type: ExerciseType.translate);

  @override
  List<Object?> get props => [id, type, prompt, correctAnswer, options];
}

class ReadAloudExercise extends Exercise {
  final String expectedPhrase;
  final String locale;

  const ReadAloudExercise({
    required super.id,
    required super.prompt,
    required this.expectedPhrase,
    this.locale = 'es-ES',
  }) : super(type: ExerciseType.readAloud);

  @override
  List<Object?> get props => [id, type, prompt, expectedPhrase, locale];
}

class FillBlankExercise extends Exercise {
  final String sentenceBefore;
  final String sentenceAfter;
  final String correctAnswer;
  final List<String> wordChoices;

  const FillBlankExercise({
    required super.id,
    required super.prompt,
    required this.sentenceBefore,
    required this.sentenceAfter,
    required this.correctAnswer,
    required this.wordChoices,
  }) : super(type: ExerciseType.fillBlank);

  @override
  List<Object?> get props =>
      [id, type, prompt, sentenceBefore, sentenceAfter, correctAnswer, wordChoices];
}

class ChatCompleteExercise extends Exercise {
  final String speakerName;
  final String speakerMessage;
  final String correctResponse;
  final List<String> responseOptions;

  const ChatCompleteExercise({
    required super.id,
    required super.prompt,
    required this.speakerName,
    required this.speakerMessage,
    required this.correctResponse,
    required this.responseOptions,
  }) : super(type: ExerciseType.chatComplete);

  @override
  List<Object?> get props =>
      [id, type, prompt, speakerName, speakerMessage, correctResponse, responseOptions];
}
