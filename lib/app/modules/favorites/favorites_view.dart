import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../core/widgets/status_banner.dart';
import '../../core/widgets/travely_buttons.dart';
import '../../core/widgets/travely_logo.dart';
import '../../data/models/favorite_phrase.dart';
import '../../data/models/language_model.dart';
import '../../routes/app_routes.dart';
import '../main_nav/main_nav_controller.dart';
import 'favorites_controller.dart';

/// Favorites list screen matching `Favorites — List.png` and
/// `State — Empty Favorites.png`.
class FavoritesView extends GetView<FavoritesController> {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    final categories = [FavoriteCategories.all, ...FavoriteCategories.values];

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.accentOrange,
        onRefresh: controller.loadFavorites,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            TravelyHeaderBar(
              title: 'Favorites',
              subtitle: 'Your saved phrases for the road.',
              trailing: Material(
                color: AppColors.accentOrange,
                borderRadius: AppRadius.pillAll,
                child: InkWell(
                  key: const Key('add_favorite_button'),
                  onTap: () => Get.toNamed(Routes.favoriteForm),
                  borderRadius: AppRadius.pillAll,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 17,
                          color: AppColors.ink900,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('favorites_search_field'),
              controller: controller.searchController,
              onChanged: controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search saved phrases',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.mutedText,
                ),
                border: OutlineInputBorder(
                  borderRadius: AppRadius.pillAll,
                  borderSide: BorderSide(color: AppColors.surfaceBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.pillAll,
                  borderSide: BorderSide(color: AppColors.surfaceBorder),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final cat = categories[index];
                  return Obx(() {
                    final selected = controller.selectedCategory.value == cat;
                    final isAll = cat == FavoriteCategories.all;
                    final bg = selected
                        ? (isAll ? AppColors.ink900 : AppColors.accentSoft)
                        : AppColors.surfaceSoft;
                    final fg = selected
                        ? (isAll
                              ? AppColors.surfaceWhite
                              : AppColors.accentOrange)
                        : AppColors.ink950;

                    return GestureDetector(
                      key: Key('category_chip_$cat'),
                      onTap: () => controller.setCategory(cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: AppRadius.pillAll,
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Obx(() {
              final status = controller.statusMessage.value;
              if (status != null) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: StatusBanner.success(
                    title: 'All set',
                    message: status,
                    onClose: controller.clearStatus,
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
            Obx(() {
              final err = controller.errorMessage.value;
              if (err != null) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: StatusBanner.error(
                    title: 'Could not sync favorites',
                    message: err,
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
            Obx(() {
              if (controller.isLoading.value) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accentOrange,
                    ),
                  ),
                );
              }

              final items = controller.filteredFavorites;
              if (controller.allFavorites.isEmpty) {
                return _EmptyFavoritesState(
                  onStartTranslating: () {
                    if (Get.isRegistered<MainNavController>()) {
                      Get.find<MainNavController>().changeTab(0);
                    }
                  },
                );
              }

              if (items.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: AppRadius.lgAll,
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 36,
                        color: AppColors.mutedText,
                      ),
                      SizedBox(height: AppSpacing.sm),
                      Text(
                        'No matching phrases',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Try a different keyword or category filter.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saved for the road',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${items.length} ${items.length == 1 ? 'phrase' : 'phrases'}',
                    style: TextStyle(fontSize: 12, color: AppColors.mutedText),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...items.map(
                    (phrase) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _FavoriteCard(
                        phrase: phrase,
                        onSpeak: () => Get.toNamed(
                          Routes.tts,
                          arguments: {
                            'sourceText': phrase.sourceText,
                            'translatedText': phrase.translatedText,
                            'sourceLanguage':
                                LanguageModel.findByNameOrCode(
                                  phrase.sourceLanguage,
                                ) ??
                                LanguageModel.byCode('en'),
                            'targetLanguage':
                                LanguageModel.findByNameOrCode(
                                  phrase.targetLanguage,
                                ) ??
                                LanguageModel.byCode('id'),
                          },
                        ),
                        onCopy: () => controller.copyPhrase(phrase),
                        onEdit: () => Get.toNamed(
                          Routes.favoriteForm,
                          arguments: {'phrase': phrase},
                        ),
                        onDelete: () async {
                          final confirmed = await TravelyConfirmationDialog.show(
                            context,
                            title: 'Delete this favorite?',
                            description:
                                'This will remove “${phrase.sourceText}” from your saved phrases.',
                            confirmLabel: 'Delete',
                          );
                          if (confirmed) {
                            await controller.deleteFavorite(phrase.id);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.phrase,
    required this.onSpeak,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  final FavoritePhrase phrase;
  final VoidCallback onSpeak;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  phrase.category,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentOrange,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                key: Key('favorite_speak_${phrase.id}'),
                onPressed: onSpeak,
                tooltip: 'Speak',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.volume_up_outlined,
                  size: 19,
                  color: AppColors.ink950,
                ),
              ),
              IconButton(
                key: Key('favorite_copy_${phrase.id}'),
                onPressed: onCopy,
                tooltip: 'Copy',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: AppColors.ink950,
                ),
              ),
              IconButton(
                key: Key('favorite_edit_${phrase.id}'),
                onPressed: onEdit,
                tooltip: 'Edit',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.ink950,
                ),
              ),
              IconButton(
                key: Key('favorite_delete_${phrase.id}'),
                onPressed: onDelete,
                tooltip: 'Delete',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: AppColors.statusError,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            phrase.sourceText,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.ink950,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            phrase.translatedText,
            style: TextStyle(
              fontSize: 17,
              height: 22 / 17,
              fontWeight: FontWeight.w800,
              color: AppColors.ink900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${phrase.sourceLanguage} → ${phrase.targetLanguage}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyFavoritesState extends StatelessWidget {
  const _EmptyFavoritesState({required this.onStartTranslating});
  final VoidCallback onStartTranslating;

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.star_border_rounded,
              size: 46,
              color: AppColors.accentOrange,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Save your first phrase',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.ink900,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Translate something useful and tap Save favorite. Your future self will thank you.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 20 / 14,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TravelyPrimaryButton(
            label: 'Start translating',
            onPressed: onStartTranslating,
          ),
        ],
      ),
    );
  }
}
