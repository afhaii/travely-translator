import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../core/widgets/model_download_sheet.dart';
import '../../data/models/language_model.dart';
import '../../data/services/app_exception.dart';
import '../../data/services/translator_service.dart';

enum TranslatorUiState {
  idle,
  emptyInput,
  loading,
  success,
  unsupportedLanguage,
  failure,
}

class TranslatorController extends GetxController {
  TranslatorController({required this._translatorService});

  final TranslatorService _translatorService;

  static const int maxCharacters = 500;
  static const List<String> quickPhrases = [
    'Where is the nearest hotel?',
    'A table for two, please.',
    'Where is the train station?',
  ];

  final inputController = TextEditingController();

  final Rx<LanguageModel> sourceLanguage = LanguageModel.byCode('en').obs;
  final Rx<LanguageModel> targetLanguage = LanguageModel.byCode('id').obs;
  final RxBool isSourceAutoDetected = true.obs;
  final Rx<TranslatorUiState> uiState = TranslatorUiState.idle.obs;

  final RxInt charCount = 0.obs;
  final RxString translatedText = ''.obs;
  final RxString lastTranslatedSource = ''.obs;
  final RxString errorMessage = ''.obs;
  final RxBool savedBannerVisible = false.obs;
  final RxBool copiedBannerVisible = false.obs;

  @override
  void onInit() {
    super.onInit();
    inputController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    charCount.value = inputController.text.length;
    if (uiState.value == TranslatorUiState.emptyInput &&
        inputController.text.trim().isNotEmpty) {
      uiState.value = TranslatorUiState.idle;
      errorMessage.value = '';
    }
    savedBannerVisible.value = false;
    copiedBannerVisible.value = false;
  }

  void selectSourceLanguage(LanguageModel language) {
    sourceLanguage.value = language;
    isSourceAutoDetected.value = false;
    if (!language.isSupported) {
      uiState.value = TranslatorUiState.unsupportedLanguage;
      errorMessage.value =
          'Try Indonesian, Japanese, Thai, French, or Spanish.';
    } else if (uiState.value == TranslatorUiState.unsupportedLanguage) {
      uiState.value = TranslatorUiState.idle;
    }
  }

  void selectTargetLanguage(LanguageModel language) {
    targetLanguage.value = language;
    if (!language.isSupported) {
      uiState.value = TranslatorUiState.unsupportedLanguage;
      errorMessage.value =
          'Try Indonesian, Japanese, Thai, French, or Spanish.';
    } else if (uiState.value == TranslatorUiState.unsupportedLanguage) {
      uiState.value = TranslatorUiState.idle;
    }
  }

  void swapLanguages() {
    final prevSource = sourceLanguage.value;
    final prevTarget = targetLanguage.value;
    sourceLanguage.value = prevTarget;
    targetLanguage.value = prevSource;
    isSourceAutoDetected.value = false;

    if (translatedText.value.isNotEmpty) {
      final previousTranslation = translatedText.value;
      inputController.text = previousTranslation;
      inputController.selection = TextSelection.fromPosition(
        TextPosition(offset: previousTranslation.length),
      );
      translate();
    }
  }

  void clearInput() {
    inputController.clear();
    translatedText.value = '';
    lastTranslatedSource.value = '';
    savedBannerVisible.value = false;
    copiedBannerVisible.value = false;
    uiState.value = TranslatorUiState.idle;
    errorMessage.value = '';
  }

  Future<void> applyQuickPhrase(String phrase) async {
    inputController.text = phrase;
    inputController.selection = TextSelection.fromPosition(
      TextPosition(offset: phrase.length),
    );
    isSourceAutoDetected.value = true;
    await translate();
  }

  Future<void> applyOcrText(String text) async {
    inputController.text = text.trim();
    inputController.selection = TextSelection.fromPosition(
      TextPosition(offset: inputController.text.length),
    );
    isSourceAutoDetected.value = true;
    await translate();
  }

  Future<void> translate({BuildContext? context}) async {
    final raw = inputController.text.trim();
    savedBannerVisible.value = false;
    copiedBannerVisible.value = false;

    if (raw.isEmpty) {
      uiState.value = TranslatorUiState.emptyInput;
      errorMessage.value = 'Add a phrase before tapping Translate.';
      return;
    }

    if (!sourceLanguage.value.isSupported || !targetLanguage.value.isSupported) {
      uiState.value = TranslatorUiState.unsupportedLanguage;
      errorMessage.value =
          'Try Indonesian, Japanese, Thai, French, or Spanish.';
      return;
    }

    uiState.value = TranslatorUiState.loading;
    errorMessage.value = '';

    try {
      if (isSourceAutoDetected.value) {
        final detection = await _translatorService.detectLanguage(raw);
        if (detection.isSupported) {
          sourceLanguage.value = LanguageModel.byCode(detection.languageCode);
        } else {
          uiState.value = TranslatorUiState.unsupportedLanguage;
          errorMessage.value =
              'Please enter a clearer phrase or pick a source language.';
          return;
        }
      }

      final result = await _translatorService.translate(
        text: raw,
        sourceLanguage: sourceLanguage.value,
        targetLanguage: targetLanguage.value,
      );

      translatedText.value = result.translatedText;
      lastTranslatedSource.value = raw;
      uiState.value = TranslatorUiState.success;
    } on ModelNotDownloadedException catch (e) {
      uiState.value = TranslatorUiState.idle;
      final activeContext = context ?? Get.context;
      if (activeContext != null && activeContext.mounted) {
        final shouldDownload = await ModelDownloadSheet.show(
          activeContext,
          languageName: e.languageName,
          sizeMb: e.sizeMb,
        );
        if (shouldDownload) {
          uiState.value = TranslatorUiState.loading;
          try {
            await _translatorService.downloadModel(e.languageCode);
          } on AppException catch (downloadError) {
            uiState.value = TranslatorUiState.failure;
            errorMessage.value = downloadError.message;
            return;
          } catch (_) {
            uiState.value = TranslatorUiState.failure;
            errorMessage.value =
                'Could not download ${e.languageName} model. Check your internet connection.';
            return;
          }
          if (activeContext.mounted) {
            await translate(context: activeContext);
          } else {
            await translate();
          }
        }
      } else {
        errorMessage.value = e.message;
      }
    } on UnsupportedLanguageException catch (e) {
      uiState.value = TranslatorUiState.unsupportedLanguage;
      errorMessage.value = e.message;
    } on AppException catch (e) {
      uiState.value = TranslatorUiState.failure;
      errorMessage.value = e.message;
    } catch (_) {
      uiState.value = TranslatorUiState.failure;
      errorMessage.value = 'Check your API connection and try again.';
    }
  }

  Future<void> copyTranslation() async {
    if (translatedText.value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: translatedText.value));
    copiedBannerVisible.value = true;
  }

  void markSavedToFavorites() {
    savedBannerVisible.value = true;
  }

  @override
  void onClose() {
    inputController.removeListener(_onTextChanged);
    inputController.dispose();
    super.onClose();
  }
}
