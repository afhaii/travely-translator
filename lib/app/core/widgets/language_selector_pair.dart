import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Source & Target language card pair with circular black swap button,
/// matching `Empty.png`, `Translation Success.png`, and `Favorites — Add Edit Favorite.png`.
class LanguageSelectorPair extends StatelessWidget {
  const LanguageSelectorPair({
    super.key,
    required this.sourceLabel,
    required this.sourceValue,
    required this.targetLabel,
    required this.targetValue,
    required this.onTapSource,
    required this.onTapTarget,
    this.onSwap,
  });

  final String sourceLabel;
  final String sourceValue;
  final String targetLabel;
  final String targetValue;
  final VoidCallback onTapSource;
  final VoidCallback onTapTarget;
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _LanguageCard(
                label: sourceLabel,
                value: sourceValue,
                isHighlighted: false,
                onTap: onTapSource,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _LanguageCard(
                label: targetLabel,
                value: targetValue,
                isHighlighted: true,
                onTap: onTapTarget,
              ),
            ),
          ],
        ),
        if (onSwap != null) ...[
          const SizedBox(height: AppSpacing.xs + 2),
          Center(
            child: Semantics(
              button: true,
              label: 'Swap languages',
              child: Material(
                color: AppColors.ink900,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onSwap,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.swap_horiz_rounded,
                      color: AppColors.accentOrange,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.label,
    required this.value,
    required this.isHighlighted,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool isHighlighted;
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
            horizontal: AppSpacing.sm + 2,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(
              color: isHighlighted
                  ? AppColors.accentOrange
                  : AppColors.surfaceBorder,
              width: isHighlighted ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.language_rounded,
                  size: 16,
                  color: AppColors.accentOrange,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        height: 18 / 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AppColors.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
