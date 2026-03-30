import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/exercise.dart';
import '../../../injection.dart';
import '../../../services/tts_service.dart';
import '../bloc/lesson_bloc.dart';
import '../bloc/lesson_event.dart';
import '../bloc/lesson_state.dart';

class ChatCompleteExerciseWidget extends StatefulWidget {
  final ChatCompleteExercise exercise;

  const ChatCompleteExerciseWidget({super.key, required this.exercise});

  @override
  State<ChatCompleteExerciseWidget> createState() =>
      _ChatCompleteExerciseWidgetState();
}

class _ChatCompleteExerciseWidgetState
    extends State<ChatCompleteExerciseWidget> {
  final TtsService _ttsService = sl<TtsService>();
  String? _selectedResponse;
  bool _isSpeaking = false;

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _speakMessage() async {
    if (_isSpeaking) return;
    setState(() => _isSpeaking = true);
    await _ttsService.speak(widget.exercise.speakerMessage, locale: 'es-ES');
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => _isSpeaking = false);
  }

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
                'Complete the chat',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Speaker message (left side)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar with character color
                  _buildSpeakerAvatar(),
                  const SizedBox(width: 12),
                  // Speech bubble
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.darkSurface,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                        border: Border.all(
                          color: AppTheme.lockedNodeGrey,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tappable speaker icon with TTS
                          GestureDetector(
                            onTap: _speakMessage,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _isSpeaking
                                    ? AppTheme.gemBlue.withValues(alpha: 0.25)
                                    : Colors.transparent,
                              ),
                              child: Icon(
                                Icons.volume_up_rounded,
                                color: _isSpeaking
                                    ? Colors.white
                                    : AppTheme.gemBlue,
                                size: 24,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildDashedText(
                              widget.exercise.speakerMessage,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // User response area (right side)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      constraints: const BoxConstraints(minHeight: 56),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(4),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                        border: Border.all(
                          color: _selectedResponse != null
                              ? AppTheme.primaryGreen.withValues(alpha: 0.5)
                              : AppTheme.lockedNodeGrey,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _selectedResponse ?? '...',
                        style: TextStyle(
                          color: _selectedResponse != null
                              ? Colors.white
                              : AppTheme.textDarkGrey,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // User avatar
                  _buildUserAvatar(),
                ],
              ),
              const SizedBox(height: 32),

              // Response options
              ...widget.exercise.responseOptions.map((option) {
                final isSelected = _selectedResponse == option;
                Color? borderColor;

                if (isShowingResult && inProgress != null) {
                  if (option == widget.exercise.correctResponse) {
                    borderColor = AppTheme.correctGreen;
                  } else if (isSelected &&
                      option != widget.exercise.correctResponse) {
                    borderColor = AppTheme.incorrectRed;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: isShowingResult
                        ? null
                        : () {
                            setState(() => _selectedResponse = option);
                          },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.darkSurface
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: borderColor ??
                              (isSelected
                                  ? AppTheme.textGrey
                                  : AppTheme.lockedNodeGrey),
                          width: borderColor != null ? 2 : 1.5,
                        ),
                      ),
                      child: Text(
                        option,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppTheme.textGrey,
                          fontSize: 15,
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
                    onPressed: _selectedResponse != null
                        ? () {
                            context.read<LessonBloc>().add(
                                  TranslateAnswerSubmitted(_selectedResponse!),
                                );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedResponse != null
                          ? AppTheme.checkButtonActive
                          : AppTheme.checkButtonInactive,
                      foregroundColor: _selectedResponse != null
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

  /// Speaker avatar — brown skin with dark hair like image5
  Widget _buildSpeakerAvatar() {
    final name = widget.exercise.speakerName;
    // Deterministic color based on speaker name
    final hue = (name.codeUnits.fold<int>(0, (a, b) => a + b) * 37) % 360;
    final skinColor = HSLColor.fromAHSL(1, hue.toDouble(), 0.4, 0.45).toColor();
    final hairColor =
        HSLColor.fromAHSL(1, (hue + 30.0) % 360, 0.3, 0.3).toColor();

    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Face
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: skinColor,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Eyes
                Positioned(
                  top: 16,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Center(
                          child: Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Center(
                          child: Container(
                            width: 4,
                            height: 4,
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
                // Mouth
                Positioned(
                  top: 28,
                  child: Container(
                    width: 10,
                    height: 5,
                    decoration: BoxDecoration(
                      color: skinColor
                          .withValues(alpha: 0.6),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Hair
          Positioned(
            top: 0,
            child: Container(
              width: 44,
              height: 20,
              decoration: BoxDecoration(
                color: hairColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// User avatar — purple hair like image5
  Widget _buildUserAvatar() {
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE8C4A0),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Eyes (slightly annoyed like image)
                Positioned(
                  top: 16,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1A1A2E),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 8,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1A1A2E),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Mouth
                Positioned(
                  top: 26,
                  child: Container(
                    width: 6,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Color(0xFFCC9070),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Purple hair
          Positioned(
            top: -2,
            child: Container(
              width: 50,
              height: 26,
              decoration: const BoxDecoration(
                color: AppTheme.lightningPurple,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
            ),
          ),
          // Hair side left
          Positioned(
            top: 12,
            left: 0,
            child: Container(
              width: 8,
              height: 24,
              decoration: BoxDecoration(
                color: AppTheme.lightningPurple,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          // Hair side right
          Positioned(
            top: 12,
            right: 0,
            child: Container(
              width: 8,
              height: 24,
              decoration: BoxDecoration(
                color: AppTheme.lightningPurple,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Renders text with dashed underline on each word (like image5)
  Widget _buildDashedText(String text) {
    final words = text.split(' ');
    return Wrap(
      spacing: 4,
      runSpacing: 6,
      children: words.map((word) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              word,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            CustomPaint(
              size: Size(word.length * 8.5, 2),
              painter: _DashedLinePainter(color: AppTheme.textGrey),
            ),
          ],
        );
      }).toList(),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    double startX = 0;
    const dashWidth = 4.0;
    const dashSpace = 3.0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
