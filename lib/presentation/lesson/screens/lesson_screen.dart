import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/exercise.dart';
import '../bloc/lesson_bloc.dart';
import '../bloc/lesson_event.dart';
import '../bloc/lesson_state.dart';
import '../widgets/chat_complete_exercise_widget.dart';
import '../widgets/exercise_progress_bar.dart';
import '../widgets/fill_blank_exercise_widget.dart';
import '../widgets/read_aloud_exercise_widget.dart';
import '../widgets/translate_exercise_widget.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _lessonCompleted = false;

  Future<bool> _onWillPop(BuildContext context) async {
    if (_lessonCompleted) return true;

    final state = context.read<LessonBloc>().state;
    if (state is! LessonInProgress) return true;

    final result = await _showQuitDialog(context, state);
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.darkBg,
        body: SafeArea(
          child: BlocConsumer<LessonBloc, LessonState>(
            listener: (context, state) {
              if (state is LessonComplete) {
                _lessonCompleted = true;
                _showCompletionDialog(context, state);
              }
            },
            builder: (context, state) {
              if (state is LessonLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryGreen),
                );
              }

              if (state is LessonError) {
                return Center(
                  child: Text(state.message,
                      style: const TextStyle(color: Colors.white)),
                );
              }

              if (state is LessonInProgress) {
                return _buildExerciseView(context, state);
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseView(BuildContext context, LessonInProgress state) {
    final exercise = state.lesson.exercises[state.currentExerciseIndex];

    return Column(
      children: [
        // Top bar: close + progress + hearts
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              IconButton(
                onPressed: () async {
                  final shouldPop = await _onWillPop(context);
                  if (shouldPop && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.close, color: AppTheme.textGrey, size: 28),
              ),
              Expanded(
                child: ExerciseProgressBar(progress: state.progressFraction),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Icon(Icons.bolt, color: AppTheme.lightningPurple, size: 20),
                  const SizedBox(width: 2),
                  const Text(
                    '24',
                    style: TextStyle(
                      color: AppTheme.lightningPurple,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Exercise content
        Expanded(
          child: switch (exercise) {
            TranslateExercise() =>
              TranslateExerciseWidget(
                  key: ValueKey(exercise.id), exercise: exercise),
            ReadAloudExercise() =>
              ReadAloudExerciseWidget(
                  key: ValueKey(exercise.id), exercise: exercise),
            FillBlankExercise() =>
              FillBlankExerciseWidget(
                  key: ValueKey(exercise.id), exercise: exercise),
            ChatCompleteExercise() =>
              ChatCompleteExerciseWidget(
                  key: ValueKey(exercise.id), exercise: exercise),
          },
        ),

        // Bottom result bar
        if (state.isShowingResult)
          _buildResultBar(context, state),
      ],
    );
  }

  Widget _buildResultBar(BuildContext context, LessonInProgress state) {
    final isCorrect = state.lastAnswerCorrect == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isCorrect
            ? AppTheme.correctGreen.withValues(alpha: 0.15)
            : AppTheme.incorrectRed.withValues(alpha: 0.15),
        border: Border(
          top: BorderSide(
            color: isCorrect ? AppTheme.correctGreen : AppTheme.incorrectRed,
            width: 2,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect
                    ? AppTheme.correctGreen
                    : AppTheme.incorrectRed,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isCorrect
                      ? 'Great job!'
                      : 'Correct answer: ${state.lastCorrectAnswer}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isCorrect
                        ? AppTheme.correctGreen
                        : AppTheme.incorrectRed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () =>
                  context.read<LessonBloc>().add(NextExerciseRequested()),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isCorrect ? AppTheme.correctGreen : AppTheme.incorrectRed,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'CONTINUE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showQuitDialog(BuildContext context, LessonInProgress state) {
    final answered = state.currentExerciseIndex + (state.isShowingResult ? 1 : 0);
    final total = state.lesson.exercises.length;
    final progress = total > 0 ? answered / total : 0.0;
    final lessonTitle = state.lesson.title;
    final stepNumber = state.lesson.orderIndex;

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sad owl mascot
              SizedBox(
                width: 90,
                height: 90,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.streakOrange.withValues(alpha: 0.15),
                      ),
                    ),
                    // Owl body
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF58CC02), Color(0xFF4BAC00)],
                        ),
                      ),
                    ),
                    // Sad eyes
                    Positioned(
                      top: 28,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Left sad eye
                          Container(
                            width: 14,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: const Color(0xFF4BAC00), width: 1.5),
                            ),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Right sad eye
                          Container(
                            width: 14,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: const Color(0xFF4BAC00), width: 1.5),
                            ),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Sad mouth
                    Positioned(
                      top: 46,
                      child: Container(
                        width: 12,
                        height: 6,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFF4BAC00), width: 2),
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(6),
                            bottomRight: Radius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Title with lesson info
              const Text(
                'Quiz Not Completed!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              // Lesson badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.streakOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.streakOrange.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.menu_book_rounded, color: AppTheme.streakOrange, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Step $stepNumber — $lessonTitle',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.streakOrange,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'You answered $answered of $total questions.\nYour progress will be lost if you leave.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textGrey,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              // Progress indicator
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: AppTheme.darkSurface,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.streakOrange),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${(progress * 100).toInt()}% completed',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textGrey,
                ),
              ),
              const SizedBox(height: 24),
              // Retry button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                    context
                        .read<LessonBloc>()
                        .add(LessonStarted(state.lesson.id));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.replay_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'RETRY QUIZ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Go back button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textGrey,
                    side: const BorderSide(color: AppTheme.textGrey, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'GO BACK',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCompletionDialog(BuildContext context, LessonComplete state) {
    if (state.passed) {
      _showPassedDialog(context, state);
    } else {
      _showFailedDialog(context, state);
    }
  }

  void _showPassedDialog(BuildContext context, LessonComplete state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.goldYellow.withValues(alpha: 0.2),
                ),
                child:
                    const Icon(Icons.star, size: 48, color: AppTheme.goldYellow),
              ),
              const SizedBox(height: 20),
              const Text(
                'Lesson Complete!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${state.correctCount}/${state.totalCount} correct',
                style: const TextStyle(fontSize: 18, color: AppTheme.textGrey),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bolt,
                      color: AppTheme.goldYellow, size: 28),
                  const SizedBox(width: 4),
                  Text(
                    '+${state.xpEarned} XP',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.goldYellow,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(); // close dialog
                    Navigator.of(context).pop(); // go back to learning path
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'CONTINUE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFailedDialog(BuildContext context, LessonComplete state) {
    final wrongCount = state.totalCount - state.correctCount;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sad owl
              SizedBox(
                width: 90,
                height: 90,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.incorrectRed.withValues(alpha: 0.15),
                      ),
                    ),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF58CC02), Color(0xFF4BAC00)],
                        ),
                      ),
                    ),
                    // Sad eyes (looking down)
                    Positioned(
                      top: 28,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 14,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: const Color(0xFF4BAC00), width: 1.5),
                            ),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 6, height: 5,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 14,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: const Color(0xFF4BAC00), width: 1.5),
                            ),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 6, height: 5,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Sad frown
                    Positioned(
                      top: 44,
                      child: Container(
                        width: 12,
                        height: 6,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFF4BAC00), width: 2),
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(6),
                            bottomRight: Radius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Title
              const Text(
                'Quiz Not Completed!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              // Score
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.incorrectRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.incorrectRed.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.close_rounded, color: AppTheme.incorrectRed, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '$wrongCount wrong answer${wrongCount > 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.incorrectRed,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${state.correctCount}/${state.totalCount} correct',
                style: const TextStyle(fontSize: 14, color: AppTheme.textGrey),
              ),
              const SizedBox(height: 12),
              const Text(
                'You need all answers correct to\ncomplete the quiz. Try again!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textGrey,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              // Retry button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _lessonCompleted = false;
                    context
                        .read<LessonBloc>()
                        .add(LessonStarted(state.lessonId));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.replay_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'RETRY QUIZ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Go back button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textGrey,
                    side: const BorderSide(color: AppTheme.textGrey, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'GO BACK',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
