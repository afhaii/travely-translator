import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../data/models/language_model.dart';
import '../../data/services/tts_service.dart';

class TtsController extends GetxController {
  TtsController({required this._ttsService});

  final TtsService _ttsService;

  final RxString sourceText = ''.obs;
  final RxString translatedText = ''.obs;
  final Rx<LanguageModel> sourceLanguage = LanguageModel.byCode('en').obs;
  final Rx<LanguageModel> targetLanguage = LanguageModel.byCode('id').obs;

  final RxBool speakTranslated = true.obs;
  final RxBool isPlaying = false.obs;
  final RxDouble playbackSpeed = 1.0.obs;
  final RxBool copied = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    sourceText.value = (args['sourceText'] as String?) ?? '';
    translatedText.value = (args['translatedText'] as String?) ?? '';
    if (args['sourceLanguage'] is LanguageModel) {
      sourceLanguage.value = args['sourceLanguage'] as LanguageModel;
    }
    if (args['targetLanguage'] is LanguageModel) {
      targetLanguage.value = args['targetLanguage'] as LanguageModel;
    }
  }

  String get activeText =>
      speakTranslated.value ? translatedText.value : sourceText.value;

  LanguageModel get activeLanguage =>
      speakTranslated.value ? targetLanguage.value : sourceLanguage.value;

  Future<void> setSpeed(double speed) async {
    playbackSpeed.value = speed;
    await _ttsService.setSpeechRate(speed);
  }

  void setSpeakTranslated(bool translated) {
    if (isPlaying.value) {
      stop();
    }
    speakTranslated.value = translated;
  }

  Future<void> play() async {
    errorMessage.value = null;
    if (isPlaying.value) {
      await stop();
    }

    final text = activeText.trim();
    final lang = activeLanguage;
    if (text.isEmpty) {
      errorMessage.value = 'Nothing to speak.';
      return;
    }

    try {
      final available = await _ttsService.isLanguageAvailable(lang.ttsLocale);
      if (!available) {
        errorMessage.value =
            'Voice engine is not available for ${lang.name} on this device.';
        return;
      }

      isPlaying.value = true;
      await _ttsService.setSpeechRate(playbackSpeed.value);
      await _ttsService.speak(
        text: text,
        locale: lang.ttsLocale,
        onComplete: () => isPlaying.value = false,
      );
    } catch (_) {
      isPlaying.value = false;
      errorMessage.value =
          'Could not play pronunciation for ${lang.name}.';
    }
  }

  Future<void> stop() async {
    await _ttsService.stop();
    isPlaying.value = false;
  }

  Future<void> copyActiveText() async {
    if (activeText.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: activeText));
    copied.value = true;
  }

  @override
  void onClose() {
    _ttsService.stop();
    super.onClose();
  }
}
