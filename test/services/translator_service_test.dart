import 'package:flutter_test/flutter_test.dart';
import 'package:travely/app/data/models/language_model.dart';
import 'package:travely/app/data/services/app_exception.dart';
import 'package:travely/app/data/services/translator_service.dart';

void main() {
  group('MockTranslatorService', () {
    test('TC-06 & TC-07: detects English and translates to Indonesian', () async {
      final service = MockTranslatorService();

      final detection = await service.detectLanguage(
        'Where is the nearest hotel?',
      );
      expect(detection.languageCode, 'en');
      expect(detection.isSupported, isTrue);

      final result = await service.translate(
        text: 'Where is the nearest hotel?',
        sourceLanguage: LanguageModel.byCode('en'),
        targetLanguage: LanguageModel.byCode('id'),
      );
      expect(result.translatedText, 'Di mana hotel terdekat?');
    });

    test('TC-09: throws ModelNotDownloadedException until model is downloaded', () async {
      final service = MockTranslatorService();
      final en = LanguageModel.byCode('en');
      final fr = LanguageModel.byCode('fr');

      await expectLater(
        service.translate(
          text: 'Where is the nearest hotel?',
          sourceLanguage: en,
          targetLanguage: fr,
        ),
        throwsA(isA<ModelNotDownloadedException>()),
      );

      await service.downloadModel('fr');
      final result = await service.translate(
        text: 'Where is the nearest hotel?',
        sourceLanguage: en,
        targetLanguage: fr,
      );
      expect(result.translatedText, 'Où est l’hôtel le plus proche ?');
    });

    test('TC-10: throws UnsupportedLanguageException for Klingon', () async {
      final service = MockTranslatorService();
      expect(
        () => service.translate(
          text: 'Hello',
          sourceLanguage: LanguageModel.byCode('en'),
          targetLanguage: LanguageModel.byCode('tlh'),
        ),
        throwsA(isA<UnsupportedLanguageException>()),
      );
    });
  });
}
