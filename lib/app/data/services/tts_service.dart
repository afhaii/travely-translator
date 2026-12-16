import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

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

/// Text-to-speech implementation backed by the device's native voice engine.
class FlutterTtsService implements TtsService {
  FlutterTtsService({FlutterTts? engine}) : _engine = engine ?? FlutterTts() {
    _engine.setCompletionHandler(_finishUtterance);
    _engine.setCancelHandler(() => _finishUtterance());
    _engine.setErrorHandler((_) => _finishUtterance());
  }

  final FlutterTts _engine;
  VoidCallback? _onComplete;
  Future<void>? _initialization;

  Future<void> _ensureInitialized() async {
    _initialization ??= _engine.awaitSpeakCompletion(true);
    await _initialization;
  }

  void _finishUtterance() {
    final callback = _onComplete;
    _onComplete = null;
    callback?.call();
  }

  Future<String?> _availableLocale(String locale) async {
    await _ensureInitialized();
    final candidates = <String>{locale};
    final languageCode = locale.split('-').first;
    if (languageCode != locale) candidates.add(languageCode);

    for (final candidate in candidates) {
      final result = await _engine.isLanguageAvailable(candidate);
      if (result == true || result == 1) return candidate;
    }
    return null;
  }

  @override
  Future<bool> isLanguageAvailable(String locale) async {
    if (locale.trim().isEmpty) return false;
    return await _availableLocale(locale) != null;
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    await _ensureInitialized();
    // The UI uses relative multipliers (0.75×, 1×, 1.25×); flutter_tts
    // expects a normalized device rate in the 0.0–1.0 range.
    final deviceRate = (rate / 2).clamp(0.1, 1.0).toDouble();
    await _engine.setSpeechRate(deviceRate);
  }

  @override
  Future<void> speak({
    required String text,
    required String locale,
    VoidCallback? onComplete,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;

    final resolvedLocale = await _availableLocale(locale);
    if (resolvedLocale == null) {
      throw StateError('No installed TTS voice for $locale.');
    }

    await _engine.setLanguage(resolvedLocale);
    _onComplete = onComplete;
    final result = await _engine.speak(trimmedText, focus: true);
    if (result != 1) {
      _onComplete = null;
      throw StateError('The device TTS engine could not start speaking.');
    }
  }

  @override
  Future<void> stop() async {
    _onComplete = null;
    await _engine.stop();
  }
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
