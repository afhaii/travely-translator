import 'package:flutter/foundation.dart';

/// Text-to-Speech contract for device pronunciation playback.
abstract class TtsService {
  Future<bool> isLanguageAvailable(String locale);

  Future<void> setSpeechRate(double rate);

  Future<void> speak({
    required String text,
    required String locale,
    VoidCallback? onComplete,
  });

  Future<void> stop();
}

/// Mock TTS service tracking active playback state and playback speed.
class MockTtsService implements TtsService {
  bool _isSpeaking = false;
  double _rate = 1.0;

  bool get isSpeaking => _isSpeaking;
  double get speechRate => _rate;

  @override
  Future<bool> isLanguageAvailable(String locale) async {
    return locale.trim().isNotEmpty;
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    _rate = rate;
  }

  @override
  Future<void> speak({
    required String text,
    required String locale,
    VoidCallback? onComplete,
  }) async {
    if (text.trim().isEmpty || locale.trim().isEmpty) {
      throw StateError('Voice engine unavailable for this language.');
    }
    _isSpeaking = true;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (_isSpeaking) {
      _isSpeaking = false;
      onComplete?.call();
    }
  }

  @override
  Future<void> stop() async {
    _isSpeaking = false;
  }
}
