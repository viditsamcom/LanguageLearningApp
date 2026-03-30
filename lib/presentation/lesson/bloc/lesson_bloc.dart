import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/repositories/lesson_repository.dart';
import '../../../domain/repositories/progress_repository.dart';
import '../../../services/speech_service.dart';
import 'lesson_event.dart';
import 'lesson_state.dart';

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  final LessonRepository lessonRepository;
  final ProgressRepository progressRepository;
  final SpeechService speechService;

  LessonBloc({
    required this.lessonRepository,
    required this.progressRepository,
    required this.speechService,
  }) : super(LessonInitial()) {
    on<LessonStarted>(_onStarted);
    on<TranslateAnswerSubmitted>(_onTranslateAnswer);
    on<SpeechResultReceived>(_onSpeechResult);
    on<NextExerciseRequested>(_onNextExercise);
    on<LessonCompleted>(_onCompleted);
  }

  Future<void> _onStarted(LessonStarted event, Emitter<LessonState> emit) async {
    debugPrint('>>> LessonBloc: Loading lesson ${event.lessonId}');
    emit(LessonLoading());
    try {
      final lesson = await lessonRepository.getLessonById(event.lessonId);
      debugPrint('>>> LessonBloc: Loaded "${lesson.title}" with ${lesson.exercises.length} exercises');
      emit(LessonInProgress(lesson: lesson, currentExerciseIndex: 0));
    } catch (e, stack) {
      debugPrint('>>> LessonBloc ERROR loading lesson: $e');
      debugPrint('>>> $stack');
      emit(LessonError(e.toString()));
    }
  }

  void _onTranslateAnswer(TranslateAnswerSubmitted event, Emitter<LessonState> emit) {
    final currentState = state;
    if (currentState is! LessonInProgress) return;

    final exercise = currentState.lesson.exercises[currentState.currentExerciseIndex];

    String correctAnswer;
    switch (exercise) {
      case TranslateExercise():
        correctAnswer = exercise.correctAnswer;
      case FillBlankExercise():
        correctAnswer = exercise.correctAnswer;
      case ChatCompleteExercise():
        correctAnswer = exercise.correctResponse;
      default:
        return;
    }

    final isCorrect = event.selectedAnswer == correctAnswer;

    emit(LessonInProgress(
      lesson: currentState.lesson,
      currentExerciseIndex: currentState.currentExerciseIndex,
      correctCount: currentState.correctCount + (isCorrect ? 1 : 0),
      lastAnswerCorrect: isCorrect,
      lastCorrectAnswer: correctAnswer,
    ));
  }

  void _onSpeechResult(SpeechResultReceived event, Emitter<LessonState> emit) {
    final currentState = state;
    if (currentState is! LessonInProgress) return;

    final exercise = currentState.lesson.exercises[currentState.currentExerciseIndex];
    if (exercise is! ReadAloudExercise) return;

    final similarity = SpeechService.calculateSimilarity(
      event.recognizedText,
      exercise.expectedPhrase,
    );
    final isCorrect = similarity >= AppConstants.speechMatchThreshold;

    emit(LessonInProgress(
      lesson: currentState.lesson,
      currentExerciseIndex: currentState.currentExerciseIndex,
      correctCount: currentState.correctCount + (isCorrect ? 1 : 0),
      lastAnswerCorrect: isCorrect,
      lastCorrectAnswer: exercise.expectedPhrase,
    ));
  }

  void _onNextExercise(NextExerciseRequested event, Emitter<LessonState> emit) {
    final currentState = state;
    if (currentState is! LessonInProgress) return;

    final nextIndex = currentState.currentExerciseIndex + 1;

    if (nextIndex >= currentState.lesson.exercises.length) {
      add(LessonCompleted());
      return;
    }

    emit(LessonInProgress(
      lesson: currentState.lesson,
      currentExerciseIndex: nextIndex,
      correctCount: currentState.correctCount,
    ));
  }

  Future<void> _onCompleted(LessonCompleted event, Emitter<LessonState> emit) async {
    final currentState = state;
    if (currentState is! LessonInProgress) return;

    final totalCount = currentState.lesson.exercises.length;
    final correctCount = currentState.correctCount;
    final allCorrect = correctCount == totalCount;

    int xp = correctCount * AppConstants.xpPerCorrectAnswer;
    if (allCorrect) {
      xp += AppConstants.xpBonusAllCorrect;
    }

    debugPrint('>>> LessonBloc: Completing lesson ${currentState.lesson.id}, score: $correctCount/$totalCount, xp: $xp, passed: $allCorrect');

    // Only save progress and unlock next lesson if ALL answers are correct
    if (allCorrect) {
      try {
        await progressRepository.completeLesson(currentState.lesson.id, xp);
        debugPrint('>>> LessonBloc: Progress saved successfully!');
      } catch (e, stack) {
        debugPrint('>>> LessonBloc ERROR saving progress: $e');
        debugPrint('>>> $stack');
      }
    }

    emit(LessonComplete(
      lessonId: currentState.lesson.id,
      levelId: currentState.lesson.levelId,
      correctCount: correctCount,
      totalCount: totalCount,
      xpEarned: allCorrect ? xp : 0,
      passed: allCorrect,
    ));
  }
}
