import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/exercise.dart';
import '../../../injection.dart';
import '../../../services/speech_service.dart';
import '../../../services/tts_service.dart';
import '../bloc/lesson_bloc.dart';
import '../bloc/lesson_event.dart';
import '../bloc/lesson_state.dart';

class ReadAloudExerciseWidget extends StatefulWidget {
  final ReadAloudExercise exercise;

  const ReadAloudExerciseWidget({super.key, required this.exercise});

  @override
  State<ReadAloudExerciseWidget> createState() =>
      _ReadAloudExerciseWidgetState();
}

class _ReadAloudExerciseWidgetState extends State<ReadAloudExerciseWidget>
    with SingleTickerProviderStateMixin {
  final SpeechService _speechService = sl<SpeechService>();
  final TtsService _ttsService = sl<TtsService>();
  bool _isListening = false;
  String _recognizedText = '';
  String? _errorMessage;
  bool _isSpeaking = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speechService.stopListening();
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _speakPhrase() async {
    if (_isSpeaking) return;
    setState(() => _isSpeaking = true);
    await _ttsService.speak(
      widget.exercise.expectedPhrase,
      locale: widget.exercise.locale,
    );
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) setState(() => _isSpeaking = false);
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speechService.stopListening();
      _pulseController.stop();
      setState(() => _isListening = false);

      if (_recognizedText.isNotEmpty && mounted) {
        context
            .read<LessonBloc>()
            .add(SpeechResultReceived(_recognizedText));
      }
    } else {
      // Clear previous error and start fresh
      setState(() {
        _isListening = true;
        _recognizedText = '';
        _errorMessage = null;
      });
      _pulseController.repeat(reverse: true);

      // Re-initialize if needed
      if (!_speechService.isAvailable) {
        await _speechService.initialize();
      }

      await _speechService.startListening(
        localeId: widget.exercise.locale,
        onResult: (text) {
          if (mounted) {
            setState(() => _recognizedText = text);
          }
        },
        onError: (error) {
          if (mounted) {
            _pulseController.stop();
            setState(() {
              _isListening = false;
              _errorMessage =
                  'Could not recognize speech. Tap the mic to retry.';
            });
          }
        },
      );
    }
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
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Read out loud',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Phrase card with tappable speaker icon
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: AppTheme.lockedNodeGrey, width: 1.5),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _speakPhrase,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isSpeaking
                              ? AppTheme.gemBlue.withValues(alpha: 0.3)
                              : Colors.transparent,
                        ),
                        child: Icon(
                          Icons.volume_up_rounded,
                          color: _isSpeaking
                              ? Colors.white
                              : AppTheme.gemBlue,
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap to listen',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textGrey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.exercise.expectedPhrase,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Real-time recognized text
              if (_recognizedText.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    '"$_recognizedText"',
                    style: TextStyle(
                      fontSize: 18,
                      color: isShowingResult
                          ? (inProgress?.lastAnswerCorrect == true
                              ? AppTheme.correctGreen
                              : AppTheme.incorrectRed)
                          : _isListening
                              ? Colors.white
                              : AppTheme.textGrey,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Error message
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.incorrectRed,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Mic button — always visible for retry
              if (!isShowingResult)
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return GestureDetector(
                      onTap: _toggleListening,
                      child: Transform.scale(
                        scale: _isListening ? _pulseAnimation.value : 1.0,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isListening
                                ? AppTheme.incorrectRed
                                : AppTheme.primaryGreen,
                            boxShadow: _isListening
                                ? [
                                    BoxShadow(
                                      color: AppTheme.incorrectRed
                                          .withValues(alpha: 0.4),
                                      blurRadius: 20,
                                      spreadRadius: 4,
                                    ),
                                  ]
                                : [
                                    BoxShadow(
                                      color: AppTheme.primaryGreen
                                          .withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                          ),
                          child: Icon(
                            _isListening
                                ? Icons.stop_rounded
                                : Icons.mic_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              if (_isListening)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Listening... Tap to stop',
                    style: TextStyle(color: AppTheme.textGrey),
                  ),
                ),

              // Retry hint when error occurred
              if (!isShowingResult && _errorMessage != null && !_isListening)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Tap the mic button to try again',
                    style: TextStyle(
                      color: AppTheme.textGrey,
                      fontSize: 13,
                    ),
                  ),
                ),

              // Result icon
              if (isShowingResult) ...[
                const SizedBox(height: 16),
                Icon(
                  inProgress?.lastAnswerCorrect == true
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: inProgress?.lastAnswerCorrect == true
                      ? AppTheme.correctGreen
                      : AppTheme.incorrectRed,
                  size: 56,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
