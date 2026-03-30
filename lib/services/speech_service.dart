import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:speech_to_text/speech_recognition_error.dart';

class SpeechService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isInitialized = false;
  Timer? _restartTimer;

  bool get isListening => _speech.isListening;
  bool get isAvailable => _isInitialized;

  Future<bool> initialize() async {
    if (_isInitialized) return true;
    try {
      _isInitialized = await _speech.initialize(
        onError: _onError,
        onStatus: _onStatus,
      );
    } catch (e) {
      _isInitialized = false;
    }
    return _isInitialized;
  }

  void Function(String)? _onStatusCallback;
  void Function(String)? _onErrorCallback;
  void Function(String)? _currentOnResult;
  String? _currentLocaleId;

  void _onError(SpeechRecognitionError error) {
    _onErrorCallback?.call(error.errorMsg);
  }

  void _onStatus(String status) {
    _onStatusCallback?.call(status);
    // Auto-restart listening if it stopped unexpectedly (e.g. silence timeout)
    if (status == 'done' || status == 'notListening') {
      _restartTimer?.cancel();
      if (_currentOnResult != null) {
        _restartTimer = Timer(const Duration(milliseconds: 300), () {
          if (_currentOnResult != null && _isInitialized) {
            _restartListening();
          }
        });
      }
    }
  }

  stt.SpeechListenOptions get _listenOptions => stt.SpeechListenOptions(
        listenMode: stt.ListenMode.dictation,
        partialResults: true,
        cancelOnError: false,
      );

  Future<void> _restartListening() async {
    if (!_isInitialized || _currentOnResult == null) return;
    try {
      await _speech.listen(
        localeId: _currentLocaleId,
        onResult: (result) {
          _currentOnResult?.call(result.recognizedWords);
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        onSoundLevelChange: null,
        listenOptions: _listenOptions,
      );
    } catch (_) {}
  }

  Future<void> startListening({
    required String localeId,
    required void Function(String recognizedText) onResult,
    void Function(String error)? onError,
    void Function(String status)? onStatus,
  }) async {
    if (!_isInitialized) {
      final success = await initialize();
      if (!success) {
        onError?.call('Speech recognition not available on this device.');
        return;
      }
    }

    _currentOnResult = onResult;
    _currentLocaleId = localeId;
    _onErrorCallback = onError;
    _onStatusCallback = onStatus;

    try {
      await _speech.listen(
        localeId: localeId,
        onResult: (result) {
          onResult(result.recognizedWords);
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        onSoundLevelChange: null,
        listenOptions: _listenOptions,
      );
    } catch (e) {
      onError?.call('Failed to start listening: $e');
    }
  }

  Future<void> stopListening() async {
    _restartTimer?.cancel();
    _currentOnResult = null;
    _currentLocaleId = null;
    _onErrorCallback = null;
    _onStatusCallback = null;
    await _speech.stop();
  }

  static double calculateSimilarity(String a, String b) {
    final normalA = a.toLowerCase().trim();
    final normalB = b.toLowerCase().trim();

    if (normalA == normalB) return 1.0;
    if (normalA.isEmpty || normalB.isEmpty) return 0.0;

    final wordsA = normalA.split(RegExp(r'\s+'));
    final wordsB = normalB.split(RegExp(r'\s+'));

    int matchCount = 0;
    for (final word in wordsA) {
      if (wordsB.contains(word)) matchCount++;
    }

    return matchCount / wordsA.length.clamp(1, wordsA.length);
  }
}
