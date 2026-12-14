import '../models/language_model.dart';
import 'app_exception.dart';

class LanguageDetectionResult {
  const LanguageDetectionResult({
    required this.languageCode,
    required this.confidence,
    required this.isSupported,
  });

  final String languageCode;
  final double confidence;
  final bool isSupported;
}

class TranslationResult {
  const TranslationResult({
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.translatedText,
  });

  final LanguageModel sourceLanguage;
  final LanguageModel targetLanguage;
  final String translatedText;
}

/// Translator contract to be implemented with Google ML Kit by Erge.
abstract class TranslatorService {
  Future<LanguageDetectionResult> detectLanguage(String text);

  Future<bool> isModelDownloaded(String languageCode);

  Future<void> downloadModel(String languageCode);

  Future<TranslationResult> translate({
    required String text,
    required LanguageModel sourceLanguage,
    required LanguageModel targetLanguage,
  });
}

/// Deterministic mock translator supporting realistic travel phrases and
/// all UI states (loading, model download, unsupported language, failure).
class MockTranslatorService implements TranslatorService {
  MockTranslatorService({
    Set<String>? downloadedModels,
    this.simulateNetworkFailure = false,
  }) : _downloadedModels = downloadedModels ?? {'en', 'id', 'ja', 'th'};

  final Set<String> _downloadedModels;
  bool simulateNetworkFailure;

  static const Map<String, Map<String, String>> _phrasebook = {
    'where is the nearest hotel?': {
      'id': 'Di mana hotel terdekat?',
      'ja': '一番近いホテルはどこですか？',
      'th': 'โรงแรมที่ใกล้ที่สุดอยู่ที่ไหน?',
      'fr': 'Où est l’hôtel le plus proche ?',
      'es': '¿Dónde está el hotel más cercano?',
      'ko': '가장 가까운 호텔이 어디인가요?',
    },
    'a table for two, please.': {
      'id': 'Meja untuk dua orang, ya.',
      'ja': '2名用のテーブルをお願いします。',
      'th': 'ขอโต๊ะสำหรับสองท่านครับ/ค่ะ',
      'fr': 'Une table pour deux, s’il vous plaît.',
      'es': 'Una mesa para dos, por favor.',
      'ko': '두 명 자리 부탁드립니다.',
    },
    'how much is this?': {
      'id': 'Berapa harganya ini?',
      'ja': 'これはいくらですか？',
      'th': 'อันนี้ราคาเท่าไหร่?',
      'fr': 'Combien coûte ceci ?',
      'es': '¿Cuánto cuesta esto?',
      'ko': '이것은 얼마인가요?',
    },
    'where is the train station?': {
      'id': 'Di mana stasiun kereta?',
      'ja': '駅はどこですか？',
      'th': 'สถานีรถไฟอยู่ที่ไหน?',
      'fr': 'Où est la gare ?',
      'es': '¿Dónde está la estación de tren?',
      'ko': '기차역이 어디인가요?',
    },
    'i need help, please.': {
      'id': 'Saya butuh bantuan, tolong.',
      'ja': '助けてください。',
      'th': 'ฉันต้องการความช่วยเหลือ',
      'fr': 'J’ai besoin d’aide, s’il vous plaît.',
      'es': 'Necesito ayuda, por favor.',
      'ko': '도움이 필요합니다.',
    },
    'di mana hotel terdekat?': {
      'en': 'Where is the nearest hotel?',
      'ja': '一番近いホテルはどこですか？',
    },
  };

  @override
  Future<LanguageDetectionResult> detectLanguage(String text) async {
    final trimmed = text.trim();
    if (trimmed.length < 2) {
      return const LanguageDetectionResult(
        languageCode: 'und',
        confidence: 0.0,
        isSupported: false,
      );
    }

    final lower = trimmed.toLowerCase();

    // Detect Japanese scripts
    if (RegExp(r'[\u3040-\u30ff\u4e00-\u9faf]').hasMatch(trimmed)) {
      return const LanguageDetectionResult(
        languageCode: 'ja',
        confidence: 0.96,
        isSupported: true,
      );
    }
    // Detect Thai script
    if (RegExp(r'[\u0E00-\u0E7F]').hasMatch(trimmed)) {
      return const LanguageDetectionResult(
        languageCode: 'th',
        confidence: 0.96,
        isSupported: true,
      );
    }
    // Detect Korean Hangul
    if (RegExp(r'[\uAC00-\uD7AF]').hasMatch(trimmed)) {
      return const LanguageDetectionResult(
        languageCode: 'ko',
        confidence: 0.96,
        isSupported: true,
      );
    }

    const idHints = [
      'di mana',
      'berapa',
      'terima kasih',
      'tolong',
      'hotel terdekat',
      'meja untuk',
      'saya ',
    ];
    if (idHints.any(lower.contains)) {
      return const LanguageDetectionResult(
        languageCode: 'id',
        confidence: 0.92,
        isSupported: true,
      );
    }

    const frHints = ['bonjour', 'merci', 'hôtel', 'où est'];
    if (frHints.any(lower.contains)) {
      return const LanguageDetectionResult(
        languageCode: 'fr',
        confidence: 0.9,
        isSupported: true,
      );
    }

    const esHints = ['dónde', 'gracias', 'hola', 'por favor'];
    if (esHints.any(lower.contains)) {
      return const LanguageDetectionResult(
        languageCode: 'es',
        confidence: 0.9,
        isSupported: true,
      );
    }

    return const LanguageDetectionResult(
      languageCode: 'en',
      confidence: 0.95,
      isSupported: true,
    );
  }

  @override
  Future<bool> isModelDownloaded(String languageCode) async {
    return _downloadedModels.contains(languageCode);
  }

  @override
  Future<void> downloadModel(String languageCode) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _downloadedModels.add(languageCode);
  }

  @override
  Future<TranslationResult> translate({
    required String text,
    required LanguageModel sourceLanguage,
    required LanguageModel targetLanguage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));

    if (simulateNetworkFailure) {
      throw const NetworkException();
    }

    if (!sourceLanguage.isSupported) {
      throw UnsupportedLanguageException(sourceLanguage.name);
    }
    if (!targetLanguage.isSupported) {
      throw UnsupportedLanguageException(targetLanguage.name);
    }

    if (!await isModelDownloaded(targetLanguage.code)) {
      throw ModelNotDownloadedException(
        languageCode: targetLanguage.code,
        languageName: targetLanguage.name,
        sizeMb: targetLanguage.modelSizeMb,
      );
    }

    final normalized = text.trim().toLowerCase();
    if (sourceLanguage.code == targetLanguage.code) {
      return TranslationResult(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        translatedText: text.trim(),
      );
    }

    final exact = _phrasebook[normalized]?[targetLanguage.code];
    if (exact != null) {
      return TranslationResult(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        translatedText: exact,
      );
    }

    final fallback = _wordByWordFallback(text.trim(), targetLanguage.code);
    return TranslationResult(
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      translatedText: fallback,
    );
  }

  String _wordByWordFallback(String text, String targetCode) {
    final cleaned = text.trim();
    return switch (targetCode) {
      'id' => '[ID] $cleaned',
      'ja' => '[JA] $cleaned',
      'th' => '[TH] $cleaned',
      'fr' => '[FR] $cleaned',
      'es' => '[ES] $cleaned',
      'ko' => '[KO] $cleaned',
      _ => cleaned,
    };
  }
}
