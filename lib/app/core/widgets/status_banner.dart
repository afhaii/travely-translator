import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum BannerTone { success, error, info }

/// Inline feedback banner matching `State — Empty Input.png`,
/// `State — Translation Failure.png`, `Translation Success.png`, and `Design System.png`.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.title,
    this.message,
    required this.tone,
    this.icon,
    this.onClose,
  });

  factory StatusBanner.success({
    Key? key,
    required String title,
    String? message,
    VoidCallback? onClose,
  }) =>
      StatusBanner(
        key: key,
        title: title,
        message: message,
        tone: BannerTone.success,
        icon: Icons.check_rounded,
        onClose: onClose,
      );

  factory StatusBanner.error({
    Key? key,
    required String title,
    String? message,
    VoidCallback? onClose,
  }) =>
      StatusBanner(
        key: key,
        title: title,
        message: message,
        tone: BannerTone.error,
        icon: Icons.error_outline_rounded,
        onClose: onClose,
      );

  final String title;
  final String? message;
  final BannerTone tone;
  final IconData? icon;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (tone) {
      BannerTone.success => (AppColors.statusSuccessSoft, AppColors.statusSuccess),
      BannerTone.error => (AppColors.statusErrorSoft, AppColors.statusError),
      BannerTone.info => (AppColors.accentSoft, AppColors.accentOrange),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 18, color: fg),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
                if (message != null && message!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    message!,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 17 / 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: Icon(Icons.close_rounded, size: 16, color: fg),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            ),
        ],
      ),
    );
  }
}
