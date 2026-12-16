import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/language_selector_pair.dart';
import '../../core/widgets/status_banner.dart';
import '../../core/widgets/travely_buttons.dart';
import '../../data/models/favorite_phrase.dart';
import '../../data/models/language_model.dart';
import '../../routes/app_routes.dart';
import 'favorites_controller.dart';

/// Add / Edit Favorite phrase form matching `Favorites — Add Edit Favorite.png`
/// and PRD FR-07 & FR-09.
class FavoriteFormView extends StatefulWidget {
  const FavoriteFormView({super.key});

  @override
  State<FavoriteFormView> createState() => _FavoriteFormViewState();
}

class _FavoriteFormViewState extends State<FavoriteFormView> {
  final _sourceController = TextEditingController();
  final _translatedController = TextEditingController();

  FavoritePhrase? _editing;
  String _sourceLanguage = 'English';
  String _targetLanguage = 'Indonesian';
  String _category = FavoriteCategories.values.first;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final phrase = args['phrase'];
    if (phrase is FavoritePhrase) {
      _editing = phrase;
      _sourceController.text = phrase.sourceText;
      _translatedController.text = phrase.translatedText;
      _sourceLanguage = phrase.sourceLanguage;
      _targetLanguage = phrase.targetLanguage;
      _category = phrase.category;
    } else {
      _sourceController.text = (args['sourceText'] as String?) ?? '';
      _translatedController.text = (args['translatedText'] as String?) ?? '';
      _sourceLanguage = (args['sourceLanguage'] as String?) ?? 'English';
      _targetLanguage = (args['targetLanguage'] as String?) ?? 'Indonesian';
    }
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _translatedController.dispose();
    super.dispose();
  }

  Future<void> _pickLanguage({required bool isSource}) async {
    final currentName = isSource ? _sourceLanguage : _targetLanguage;
    final current =
        LanguageModel.findByNameOrCode(currentName) ??
        LanguageModel.byCode(isSource ? 'en' : 'id');
    final picked = await Get.toNamed(
      Routes.languageSelection,
      arguments: {
        'isSource': isSource,
        'selectedCode': current.code,
        'isAutoDetected': false,
      },
    );
    if (picked is LanguageModel && picked.isSupported) {
      setState(() {
        if (isSource) {
          _sourceLanguage = picked.name;
        } else {
          _targetLanguage = picked.name;
        }
      });
    }
  }

  Future<void> _save() async {
    final source = _sourceController.text.trim();
    final translated = _translatedController.text.trim();

    if (source.isEmpty || translated.isEmpty) {
      setState(() {
        _validationError =
            'Original phrase and translated phrase are both required.';
      });
      return;
    }

    setState(() => _validationError = null);

    final controller = Get.find<FavoritesController>();
    final bool ok;
    if (_editing != null) {
      ok = await controller.updateFavorite(
        id: _editing!.id,
        sourceText: source,
        translatedText: translated,
        sourceLanguage: _sourceLanguage,
        targetLanguage: _targetLanguage,
        category: _category,
      );
    } else {
      ok = await controller.createFavorite(
        sourceText: source,
        translatedText: translated,
        sourceLanguage: _sourceLanguage,
        targetLanguage: _targetLanguage,
        category: _category,
      );
    }

    if (!mounted) return;
    if (!ok) {
      setState(
        () => _validationError =
            controller.errorMessage.value ?? 'Could not save phrase.',
      );
      return;
    }
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    final favoritesController = Get.find<FavoritesController>();
    final isEdit = _editing != null;

    return Scaffold(
      backgroundColor: AppColors.surfaceCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.chevron_left_rounded, size: 28),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit ? 'Edit favorite' : 'Add favorite',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink900,
                          ),
                        ),
                        Text(
                          'Keep this phrase ready for later.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Phrase details',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink900,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _FormInputCard(
                label: 'Original phrase',
                hint: 'Where is the nearest hotel?',
                fieldKey: const Key('favorite_source_field'),
                controller: _sourceController,
              ),
              const SizedBox(height: AppSpacing.md),
              _FormInputCard(
                label: 'Translated phrase',
                hint: 'Di mana hotel terdekat?',
                fieldKey: const Key('favorite_translated_field'),
                controller: _translatedController,
              ),
              const SizedBox(height: AppSpacing.md),
              LanguageSelectorPair(
                sourceLabel: 'Source language',
                sourceValue: _sourceLanguage,
                targetLabel: 'Target language',
                targetValue: _targetLanguage,
                onTapSource: () => _pickLanguage(isSource: true),
                onTapTarget: () => _pickLanguage(isSource: false),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Category',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink900,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: FavoriteCategories.values.map((cat) {
                  final selected = _category == cat;
                  return ChoiceChip(
                    key: Key('form_category_$cat'),
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = cat),
                    showCheckmark: false,
                    selectedColor: AppColors.accentSoft,
                    backgroundColor: AppColors.surfaceSoft,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.pillAll,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? AppColors.accentOrange
                          : AppColors.ink950,
                    ),
                  );
                }).toList(),
              ),
              if (_validationError != null) ...[
                const SizedBox(height: AppSpacing.md),
                StatusBanner.error(
                  title: 'Check your phrase',
                  message: _validationError,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Obx(
                () => TravelyPrimaryButton(
                  key: const Key('save_favorite_submit_button'),
                  label: 'Save favorite',
                  isLoading: favoritesController.isSaving.value,
                  onPressed: _save,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormInputCard extends StatelessWidget {
  const _FormInputCard({
    required this.label,
    required this.hint,
    required this.fieldKey,
    required this.controller,
  });

  final String label;
  final String hint;
  final Key fieldKey;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedText,
            ),
          ),
          TextField(
            key: fieldKey,
            controller: controller,
            maxLines: 3,
            minLines: 2,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.ink900,
            ),
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ],
      ),
    );
  }
}
