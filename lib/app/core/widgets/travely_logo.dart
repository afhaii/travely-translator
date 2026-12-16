import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

/// Brand icon loaded from `assets/images/Travely Translator Icon.svg`.
class TravelyLogoIcon extends StatelessWidget {
  const TravelyLogoIcon({
    super.key,
    this.size = 44,
    this.showRoundedBackdrop = false,
  });

  final double size;
  final bool showRoundedBackdrop;

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    final svg = SvgPicture.asset(
      'assets/images/Travely Translator Icon.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (!showRoundedBackdrop) return svg;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: AppColors.ink900,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: svg,
    );
  }
}

/// Top brand header matching `Empty.png`, `Favorites — List.png`, and `travely-ocr-camera.png`.
class TravelyHeaderBar extends StatelessWidget {
  const TravelyHeaderBar({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const TravelyLogoIcon(size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  height: 24 / 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: AppColors.ink900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}
