import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/language_model.dart';

/// Language picker screen matching `Core — Language Selection.png`.
class LanguageSelectionView extends StatefulWidget {
  const LanguageSelectionView({super.key});

  @override
  State<LanguageSelectionView> createState() => _LanguageSelectionViewState();
}

class _LanguageSelectionViewState extends State<LanguageSelectionView> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final isSource = (args['isSource'] as bool?) ?? false;
    final selectedCode = (args['selectedCode'] as String?) ?? 'en';
    final isAutoDetected = (args['isAutoDetected'] as bool?) ?? false;

    final filtered = LanguageModel.catalog.where((lang) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return lang.name.toLowerCase().contains(q) ||
          lang.nativeName.toLowerCase().contains(q) ||
          lang.code.toLowerCase().contains(q);
    }).toList();

    final suggested = filtered.where((l) => l.isSuggested).toList();
    final others = filtered.where((l) => !l.isSuggested).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceCream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xs,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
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
                          'Choose a language',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink900,
                          ),
                        ),
                        Text(
                          isSource ? 'Source language' : 'Target language',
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
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TextField(
                key: const Key('language_search_field'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search language',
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
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                children: [
                  if (suggested.isNotEmpty) ...[
                    Text(
                      'Suggested',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...suggested.map(
                      (lang) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.xs + 2,
                        ),
                        child: _LanguageRow(
                          language: lang,
                          selected: lang.code == selectedCode,
                          badgeText: lang.code == selectedCode && isAutoDetected
                              ? 'Detected'
                              : null,
                          onTap: () => Get.back(result: lang),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (others.isNotEmpty) ...[
                    Text(
                      'All languages',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...others.map(
                      (lang) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.xs + 2,
                        ),
                        child: _LanguageRow(
                          language: lang,
                          selected: lang.code == selectedCode,
                          badgeText: lang.isSupported ? null : 'Unsupported',
                          onTap: () => Get.back(result: lang),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.language,
    required this.selected,
    required this.onTap,
    this.badgeText,
  });

  final LanguageModel language;
  final bool selected;
  final String? badgeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 2,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(
              color: selected
                  ? AppColors.accentOrange
                  : AppColors.surfaceBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.language_rounded,
                size: 20,
                color: language.isSupported
                    ? AppColors.accentOrange
                    : AppColors.mutedText,
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      language.nativeName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                    ),
                    Text(
                      '(${language.name})',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              if (badgeText != null)
                Text(
                  badgeText!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: language.isSupported
                        ? AppColors.accentOrange
                        : AppColors.statusError,
                  ),
                )
              else
                Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
            ],
          ),
        ),
      ),
    );
  }
}
