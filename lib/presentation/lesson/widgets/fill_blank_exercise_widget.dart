import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/exercise.dart';
import '../bloc/lesson_bloc.dart';
import '../bloc/lesson_event.dart';
import '../bloc/lesson_state.dart';

class FillBlankExerciseWidget extends StatefulWidget {
  final FillBlankExercise exercise;

  const FillBlankExerciseWidget({super.key, required this.exercise});

  @override
  State<FillBlankExerciseWidget> createState() =>
      _FillBlankExerciseWidgetState();
}

class _FillBlankExerciseWidgetState extends State<FillBlankExerciseWidget> {
  String? _selectedWord;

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
              // Title
              const Text(
                'Complete the sentence',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),

              // Sentence with blank
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 8,
                children: [
                  // Before text
                  ..._buildTextWords(widget.exercise.sentenceBefore),
                  // Blank slot
                  _buildBlankSlot(isShowingResult),
                  // After text
                  ..._buildTextWords(widget.exercise.sentenceAfter),
                ],
              ),
              const SizedBox(height: 60),

              // Word choices
              Center(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: widget.exercise.wordChoices.map((word) {
                    final isSelected = _selectedWord == word;
                    return GestureDetector(
                      onTap: isShowingResult
                          ? null
                          : () {
                              setState(() => _selectedWord = word);
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.darkSurface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.textGrey
                                : AppTheme.lockedNodeGrey,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          word,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textGrey,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const Spacer(),

              // CHECK button
              if (!isShowingResult)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedWord != null
                        ? () {
                            context.read<LessonBloc>().add(
                                  TranslateAnswerSubmitted(_selectedWord!),
                                );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedWord != null
                          ? AppTheme.checkButtonActive
                          : AppTheme.checkButtonInactive,
                      foregroundColor: _selectedWord != null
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

  List<Widget> _buildTextWords(String text) {
    return text.split(' ').where((w) => w.isNotEmpty).map((word) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            word,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          // Dashed underline
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              (word.length * 1.2).round().clamp(2, 8),
              (_) => Container(
                width: 6,
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                color: AppTheme.textDarkGrey,
              ),
            ),
          ),
        ],
      );
    }).toList();
  }

  Widget _buildBlankSlot(bool isShowingResult) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _selectedWord ?? '___',
          style: TextStyle(
            color: _selectedWord != null
                ? Colors.white
                : Colors.transparent,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 80,
          height: 3,
          decoration: BoxDecoration(
            color: _selectedWord != null
                ? AppTheme.gemBlue
                : AppTheme.gemBlue.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}
