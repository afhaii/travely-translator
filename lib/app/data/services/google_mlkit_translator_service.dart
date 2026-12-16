import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../models/language_model.dart';
import 'app_exception.dart';
import 'translator_service.dart';

class GoogleMlKitTranslatorService implements TranslatorService {
  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();

  TranslateLanguage? _toMlKitLanguage(String code) {
    final normalizedCode = code.toLowerCase().split('-').first;

    for (final language in TranslateLanguage.values) {
      if (language.bcpCode == normalizedCode) {
        return language;
      }
    }

    return null;
  }

  @override
  Future<LanguageDetectionResult> detectLanguage(String text) async {
    final trimmedText = text.trim();

    if (trimmedText.length < 2) {
      return const LanguageDetectionResult(
        languageCode: 'und',
        confidence: 0,
        isSupported: false,
      );
    }

    final identifier = LanguageIdentifier(confidenceThreshold: 0.5);

    try {
      final candidates = await identifier.identifyPossibleLanguages(
        trimmedText,
      );

      if (candidates.isEmpty) {
        return const LanguageDetectionResult(
          languageCode: 'und',
          confidence: 0,
          isSupported: false,
        );
      }

      final best = candidates.reduce(
        (a, b) => a.confidence >= b.confidence ? a : b,
      );
      final code = best.languageTag.toLowerCase().split('-').first;
      final appLanguage = LanguageModel.findByNameOrCode(code);

      final isSupported =
          appLanguage != null &&
          appLanguage.isSupported &&
          _toMlKitLanguage(code) != null;

      return LanguageDetectionResult(
        languageCode: code,
        confidence: best.confidence,
        isSupported: isSupported,
      );
    } finally {
      await identifier.close();
    }
  }

  @override
  Future<bool> isModelDownloaded(String languageCode) async {
    final language = _toMlKitLanguage(languageCode);
    if (language == null) return false;

    return _modelManager.isModelDownloaded(language.bcpCode);
  }

  @override
  Future<void> downloadModel(String languageCode) async {
    final language = _toMlKitLanguage(languageCode);

    if (language == null) {
      final appLanguage = LanguageModel.findByNameOrCode(languageCode);
      throw UnsupportedLanguageException(appLanguage?.name ?? languageCode);
    }

    final downloaded = await _modelManager.downloadModel(language.bcpCode);

    if (!downloaded) {
      throw const NetworkException();
    }
  }

  @override
  Future<TranslationResult> translate({
    required String text,
    required LanguageModel sourceLanguage,
    required LanguageModel targetLanguage,
  }) async {
    final source = _toMlKitLanguage(sourceLanguage.code);
    final target = _toMlKitLanguage(targetLanguage.code);

    if (!sourceLanguage.isSupported || source == null) {
      throw UnsupportedLanguageException(sourceLanguage.name);
    }

    if (!targetLanguage.isSupported || target == null) {
      throw UnsupportedLanguageException(targetLanguage.name);
    }

    if (sourceLanguage.code == targetLanguage.code) {
      return TranslationResult(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        translatedText: text.trim(),
      );
    }

    for (final language in [sourceLanguage, targetLanguage]) {
      if (!await isModelDownloaded(language.code)) {
        throw ModelNotDownloadedException(
          languageCode: language.code,
          languageName: language.name,
          sizeMb: language.modelSizeMb,
        );
      }
    }

    final translator = OnDeviceTranslator(
      sourceLanguage: source,
      targetLanguage: target,
    );

    try {
      final translatedText = await translator.translateText(text.trim());

      return TranslationResult(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        translatedText: translatedText,
      );
    } finally {
      await translator.close();
    }
  }
}
