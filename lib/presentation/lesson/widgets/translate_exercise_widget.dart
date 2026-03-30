import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/exercise.dart';
import '../bloc/lesson_bloc.dart';
import '../bloc/lesson_event.dart';
import '../bloc/lesson_state.dart';

class TranslateExerciseWidget extends StatefulWidget {
  final TranslateExercise exercise;

  const TranslateExerciseWidget({super.key, required this.exercise});

  @override
  State<TranslateExerciseWidget> createState() =>
      _TranslateExerciseWidgetState();
}

class _TranslateExerciseWidgetState extends State<TranslateExerciseWidget> {
  String? _selectedOption;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonBloc, LessonState>(
      builder: (context, state) {
        final inProgress = state is LessonInProgress ? state : null;
        final isShowingResult = inProgress?.isShowingResult ?? false;

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose the correct translation',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              // Prompt card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: AppTheme.lockedNodeGrey, width: 1.5),
                ),
                child: Text(
                  widget.exercise.prompt,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Options
              ...widget.exercise.options.map((option) {
                final isSelected = _selectedOption == option;
                Color borderColor = AppTheme.lockedNodeGrey;
                Color bgColor = Colors.transparent;

                if (isShowingResult) {
                  if (option == widget.exercise.correctAnswer) {
                    borderColor = AppTheme.correctGreen;
                    bgColor = AppTheme.correctGreen.withValues(alpha: 0.1);
                  } else if (isSelected &&
                      option != widget.exercise.correctAnswer) {
                    borderColor = AppTheme.incorrectRed;
                    bgColor = AppTheme.incorrectRed.withValues(alpha: 0.1);
                  }
                } else if (isSelected) {
                  borderColor = AppTheme.gemBlue;
                  bgColor = AppTheme.gemBlue.withValues(alpha: 0.1);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: isShowingResult
                        ? null
                        : () {
                            setState(() => _selectedOption = option);
                          },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: borderColor,
                          width: isSelected || isShowingResult ? 2 : 1.5,
                        ),
                      ),
                      child: Text(
                        option,
                        style: TextStyle(
                          fontSize: 16,
                          color: isSelected && !isShowingResult
                              ? Colors.white
                              : isShowingResult &&
                                      option == widget.exercise.correctAnswer
                                  ? AppTheme.correctGreen
                                  : Colors.white,
                          fontWeight: isSelected ||
                                  (isShowingResult &&
                                      option == widget.exercise.correctAnswer)
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              // CHECK button
              if (!isShowingResult)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedOption != null
                        ? () {
                            context.read<LessonBloc>().add(
                                  TranslateAnswerSubmitted(_selectedOption!),
                                );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedOption != null
                          ? AppTheme.checkButtonActive
                          : AppTheme.checkButtonInactive,
                      foregroundColor: _selectedOption != null
                          ? Colors.white
                          : AppTheme.textDarkGrey,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'CHECK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
