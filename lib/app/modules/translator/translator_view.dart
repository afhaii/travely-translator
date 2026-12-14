import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/language_selector_pair.dart';
import '../../core/widgets/status_banner.dart';
import '../../core/widgets/travely_buttons.dart';
import '../../core/widgets/travely_logo.dart';
import '../../data/models/language_model.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';
import '../favorites/favorites_controller.dart';
import 'translator_controller.dart';

/// Home / Translator view covering `Empty.png`, `Translation Success.png`,
/// and all states in `UI State Matrix.png`.
class TranslatorView extends GetView<TranslatorController> {
  const TranslatorView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: Obx(() {
          final state = controller.uiState.value;
          final source = controller.sourceLanguage.value;
          final target = controller.targetLanguage.value;
          final user = authController.currentUser.value;

          final (String headerSub, String heroTitle, String heroBody) =
              switch (state) {
            TranslatorUiState.emptyInput => (
                'Add a phrase to translate.',
                'Start with a phrase.',
                'Type what you need to say, then we’ll do the rest.',
              ),
            TranslatorUiState.loading => (
                'Working on your translation.',
                'One moment.',
                'Your phrase is being translated on device.',
              ),
            TranslatorUiState.success => (
                'Your translation is ready.',
                'Good to go.',
                'Keep the phrase handy for your next stop.',
              ),
            TranslatorUiState.unsupportedLanguage => (
                'Choose another language pair.',
                'That language is\nnot supported yet.',
                'We’ll keep your phrase safe while you choose a supported option.',
              ),
            TranslatorUiState.failure => (
                'We couldn’t finish that translation.',
                'Let’s try again.',
                'Your phrase is still here. Check your connection and retry.',
              ),
            TranslatorUiState.idle => (
                user != null
                    ? 'Signed in as ${user.name}'
                    : 'Translate a phrase for your next stop.',
                'Say it.\nGet there.',
                'Your pocket guide for the words between here and there.',
              ),
          };

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TravelyHeaderBar(
                title: 'Travely',
                subtitle: headerSub,
                trailing: _HeaderScanButton(
                  onTap: () => Get.toNamed(Routes.ocr),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                heroTitle,
                style: Theme.of(context).textTheme.displayLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                heroBody,
                style: const TextStyle(
                  fontSize: 15,
                  height: 22 / 15,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              LanguageSelectorPair(
                sourceLabel: 'Source language',
                sourceValue: controller.isSourceAutoDetected.value
                    ? '${source.name} · detected'
                    : source.name,
                targetLabel: 'Target language',
                targetValue: target.name,
                onTapSource: () => _openLanguagePicker(isSource: true),
                onTapTarget: () => _openLanguagePicker(isSource: false),
                onSwap: state == TranslatorUiState.loading
                    ? null
                    : controller.swapLanguages,
              ),
              const SizedBox(height: AppSpacing.md),
              _PhraseInputCard(
                controller: controller,
                hasError: state == TranslatorUiState.emptyInput,
              ),
              if (state == TranslatorUiState.emptyInput) ...[
                const SizedBox(height: AppSpacing.md),
                StatusBanner.error(
                  title: 'Nothing to translate',
                  message: controller.errorMessage.value,
                ),
              ],
              if (state == TranslatorUiState.unsupportedLanguage) ...[
                const SizedBox(height: AppSpacing.md),
                StatusBanner.error(
                  title: 'Unsupported language',
                  message: controller.errorMessage.value,
                ),
              ],
              if (state == TranslatorUiState.failure) ...[
                const SizedBox(height: AppSpacing.md),
                StatusBanner.error(
                  title: 'No connection',
                  message: controller.errorMessage.value,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              _buildActionButton(context, state),
              if (state == TranslatorUiState.idle) ...[
                const SizedBox(height: AppSpacing.sm),
                _QuickPhraseRow(onPick: controller.applyQuickPhrase),
              ],
              if (state == TranslatorUiState.success &&
                  controller.translatedText.value.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                _TranslationResultCard(
                  sourceText: controller.lastTranslatedSource.value,
                  translatedText: controller.translatedText.value,
                  sourceLanguage: source,
                  targetLanguage: target,
                  onCopy: controller.copyTranslation,
                  onSpeak: () => Get.toNamed(
                    Routes.tts,
                    arguments: {
                      'sourceText': controller.lastTranslatedSource.value,
                      'translatedText': controller.translatedText.value,
                      'sourceLanguage': source,
                      'targetLanguage': target,
                    },
                  ),
                  onSaveFavorite: () => _openSaveFavorite(
                    sourceText: controller.lastTranslatedSource.value,
                    translatedText: controller.translatedText.value,
                    sourceLanguage: source.name,
                    targetLanguage: target.name,
                  ),
                ),
              ],
              if (controller.copiedBannerVisible.value) ...[
                const SizedBox(height: AppSpacing.sm),
                StatusBanner.success(
                  title: 'Copied to clipboard',
                  message: 'Ready to paste anywhere.',
                  onClose: () => controller.copiedBannerVisible.value = false,
                ),
              ],
              if (controller.savedBannerVisible.value) ...[
                const SizedBox(height: AppSpacing.sm),
                StatusBanner.success(
                  title: 'Saved to Favorites',
                  message: 'You can find it anytime in your saved phrases.',
                  onClose: () => controller.savedBannerVisible.value = false,
                ),
              ],
            ],
          );
        }),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, TranslatorUiState state) {
    return switch (state) {
      TranslatorUiState.loading => const TravelyLoadingPill(),
      TranslatorUiState.emptyInput => TravelyPrimaryButton(
          key: const Key('translate_button'),
          label: 'Translate',
          onPressed: null,
        ),
      TranslatorUiState.unsupportedLanguage => TravelyPrimaryButton(
          key: const Key('choose_another_language_button'),
          label: 'Choose another',
          onPressed: () => _openLanguagePicker(isSource: false),
        ),
      TranslatorUiState.failure => TravelyPrimaryButton(
          key: const Key('retry_translate_button'),
          label: 'Try again',
          onPressed: () => controller.translate(context: context),
        ),
      _ => TravelyPrimaryButton(
          key: const Key('translate_button'),
          label: 'Translate',
          onPressed: () => controller.translate(context: context),
        ),
    };
  }

  Future<void> _openLanguagePicker({required bool isSource}) async {
    final current = isSource
        ? controller.sourceLanguage.value
        : controller.targetLanguage.value;
    final picked = await Get.toNamed(
      Routes.languageSelection,
      arguments: {
        'isSource': isSource,
        'selectedCode': current.code,
        'isAutoDetected': isSource && controller.isSourceAutoDetected.value,
      },
    );
    if (picked is LanguageModel) {
      if (isSource) {
        controller.selectSourceLanguage(picked);
      } else {
        controller.selectTargetLanguage(picked);
      }
    }
  }

  Future<void> _openSaveFavorite({
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    final result = await Get.toNamed(
      Routes.favoriteForm,
      arguments: {
        'sourceText': sourceText,
        'translatedText': translatedText,
        'sourceLanguage': sourceLanguage,
        'targetLanguage': targetLanguage,
      },
    );
    if (result == true) {
      controller.markSavedToFavorites();
      if (Get.isRegistered<FavoritesController>()) {
        await Get.find<FavoritesController>().loadFavorites();
      }
    }
  }
}

class _HeaderScanButton extends StatelessWidget {
  const _HeaderScanButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceSoft,
      borderRadius: AppRadius.pillAll,
      child: InkWell(
        key: const Key('open_ocr_button'),
        onTap: onTap,
        borderRadius: AppRadius.pillAll,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.document_scanner_outlined,
                size: 16,
                color: AppColors.ink900,
              ),
              SizedBox(width: 6),
              Text(
                'Scan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhraseInputCard extends StatelessWidget {
  const _PhraseInputCard({
    required this.controller,
    required this.hasError,
  });

  final TranslatorController controller;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: AppRadius.lgAll,
        border: Border.all(
          color: hasError ? AppColors.accentOrange : AppColors.surfaceBorder,
          width: hasError ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Your phrase',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedText,
                ),
              ),
              const Spacer(),
              Obx(() {
                if (controller.charCount.value == 0) {
                  return const SizedBox.shrink();
                }
                return GestureDetector(
                  key: const Key('clear_input_button'),
                  onTap: controller.clearInput,
                  child: const Text(
                    'Clear',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentOrange,
                    ),
                  ),
                );
              }),
            ],
          ),
          TextField(
            key: const Key('translator_input_field'),
            controller: controller.inputController,
            maxLines: 4,
            minLines: 3,
            maxLength: TranslatorController.maxCharacters,
            style: const TextStyle(
              fontSize: 16,
              height: 22 / 16,
              fontWeight: FontWeight.w500,
              color: AppColors.ink900,
            ),
            decoration: const InputDecoration(
              hintText: 'Where is the nearest hotel?',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
              counterText: '',
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _MiniToolChip(
                      key: const Key('input_scan_ocr_chip'),
                      icon: Icons.camera_alt_outlined,
                      label: 'Scan text',
                      onTap: () => Get.toNamed(Routes.ocr),
                    ),
                    Obx(() {
                      final text = controller.inputController.text.trim();
                      final hasText =
                          controller.charCount.value > 0 && text.isNotEmpty;
                      if (!hasText) return const SizedBox.shrink();
                      return _MiniToolChip(
                        key: const Key('input_speak_chip'),
                        icon: Icons.volume_up_outlined,
                        label: 'Speak',
                        onTap: () => Get.toNamed(
                          Routes.tts,
                          arguments: {
                            'sourceText': text,
                            'translatedText':
                                controller.translatedText.value.isNotEmpty
                                    ? controller.translatedText.value
                                    : text,
                            'sourceLanguage': controller.sourceLanguage.value,
                            'targetLanguage':
                                controller.translatedText.value.isNotEmpty
                                    ? controller.targetLanguage.value
                                    : controller.sourceLanguage.value,
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Obx(
                () => Text(
                  '${controller.charCount.value} / ${TranslatorController.maxCharacters}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniToolChip extends StatelessWidget {
  const _MiniToolChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.pillAll,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: AppRadius.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.ink950),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.ink950,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickPhraseRow extends StatelessWidget {
  const _QuickPhraseRow({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Try: restaurant · transport · hotel',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: TranslatorController.quickPhrases.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final phrase = TranslatorController.quickPhrases[index];
              return ActionChip(
                onPressed: () => onPick(phrase),
                backgroundColor: AppColors.surfaceWhite,
                side: const BorderSide(color: AppColors.surfaceBorder),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
                label: Text(
                  phrase,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink950,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TranslationResultCard extends StatelessWidget {
  const _TranslationResultCard({
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.onCopy,
    required this.onSpeak,
    required this.onSaveFavorite,
  });

  final String sourceText;
  final String translatedText;
  final LanguageModel sourceLanguage;
  final LanguageModel targetLanguage;
  final VoidCallback onCopy;
  final VoidCallback onSpeak;
  final VoidCallback onSaveFavorite;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'TRANSLATED TO ${targetLanguage.name.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.accentOrange,
                  ),
                ),
              ),
              IconButton(
                key: const Key('result_speak_button'),
                onPressed: onSpeak,
                tooltip: 'Listen to pronunciation',
                icon: const Icon(
                  Icons.volume_up_rounded,
                  color: AppColors.ink900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            translatedText,
            style: const TextStyle(
              fontSize: 22,
              height: 28 / 22,
              fontWeight: FontWeight.w800,
              color: AppColors.ink900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sourceText,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _ResultActionPill(
                  key: const Key('result_copy_button'),
                  icon: Icons.copy_rounded,
                  label: 'Copy',
                  backgroundColor: AppColors.surfaceSoft,
                  foregroundColor: AppColors.ink950,
                  onTap: onCopy,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ResultActionPill(
                  key: const Key('result_save_favorite_button'),
                  icon: Icons.bookmark_border_rounded,
                  label: 'Save favorite',
                  backgroundColor: AppColors.accentSoft,
                  foregroundColor: AppColors.accentOrange,
                  onTap: onSaveFavorite,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultActionPill extends StatelessWidget {
  const _ResultActionPill({
    super.key,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: AppRadius.pillAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillAll,
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: foregroundColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: foregroundColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
