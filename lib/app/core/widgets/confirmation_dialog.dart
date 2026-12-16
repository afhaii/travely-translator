import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Confirmation modal matching `State — Delete Confirmation.png`.
class TravelyConfirmationDialog extends StatelessWidget {
  const TravelyConfirmationDialog({
    super.key,
    required this.title,
    required this.description,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.footnote = 'This action cannot be undone.',
    this.isDestructive = true,
  });

  final String title;
  final String description;
  final String confirmLabel;
  final String cancelLabel;
  final String? footnote;
  final bool isDestructive;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String description,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
    String? footnote = 'This action cannot be undone.',
    bool isDestructive = true,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.ink900.withValues(alpha: 0.78),
      builder: (_) => TravelyConfirmationDialog(
        title: title,
        description: description,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        footnote: footnote,
        isDestructive: isDestructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Dialog(
      backgroundColor: AppColors.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                height: 28 / 22,
                fontWeight: FontWeight.w800,
                color: AppColors.ink900,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.surfaceSoft,
                        foregroundColor: AppColors.ink950,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.pillAll,
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        cancelLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: isDestructive
                            ? AppColors.statusError
                            : AppColors.accentOrange,
                        foregroundColor: isDestructive
                            ? AppColors.surfaceWhite
                            : AppColors.ink900,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.pillAll,
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        confirmLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (footnote != null && footnote!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                footnote!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
