import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/language_model.dart';
import '../../data/services/ocr_service.dart';
import '../../data/services/translator_service.dart';
import '../translator/translator_controller.dart';

class OcrController extends GetxController {
  OcrController({required this._ocrService, required this._translatorService});

  final OcrService _ocrService;
  final TranslatorService _translatorService;

  final textController = TextEditingController();

  final RxBool isScanning = false.obs;
  final RxString statusLabel = 'OCR ready'.obs;
  final RxString detectedLanguageName = 'English'.obs;
  final RxString sourceLabel = 'Tap camera or gallery to scan'.obs;
  final RxnString errorMessage = RxnString();

  Future<void> scan(OcrSource source) async {
    isScanning.value = true;
    errorMessage.value = null;
    statusLabel.value = 'Scanning...';

    try {
      final result = await _ocrService.scanText(source);
      if (result == null) {
        // The user cancelled the camera/gallery picker; keep the current text.
        statusLabel.value = 'Ready';
        return;
      }
      if (result.extractedText.trim().isEmpty) {
        statusLabel.value = 'No text found';
        errorMessage.value =
            'No readable text detected in this image. Try another photo.';
        return;
      }

      textController.text = result.extractedText;
      sourceLabel.value = result.sourceLabel;

      final detected = await _translatorService.detectLanguage(
        result.extractedText,
      );
      if (detected.isSupported) {
        detectedLanguageName.value = LanguageModel.byCode(detected.languageCode)
            .name;
      }
      statusLabel.value = 'Text detected';
    } catch (_) {
      statusLabel.value = 'OCR error';
      errorMessage.value = 'Could not extract text from the selected image.';
    } finally {
      isScanning.value = false;
    }
  }

  Future<void> sendToTranslator() async {
    final text = textController.text.trim();
    if (text.isEmpty) {
      errorMessage.value = 'Scan an image or enter recognized text first.';
      return;
    }
    final translatorController = Get.find<TranslatorController>();
    Get.back();
    await translatorController.applyOcrText(text);
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}
