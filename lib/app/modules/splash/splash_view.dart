import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/travely_logo.dart';
import 'splash_controller.dart';

/// Splash screen matching `Core — Splash.png`.
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    // Ensure controller lifecycle starts when view builds.
    controller;

    return Scaffold(
      backgroundColor: AppColors.surfaceCream,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                const TravelyLogoIcon(size: 72),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Travely',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 40,
                    height: 44 / 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.0,
                    color: AppColors.ink900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'TRANSLATOR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                    color: AppColors.accentOrange,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Travel with words on your side.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: AppColors.mutedText),
                ),
                const Spacer(flex: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: AppRadius.pillAll,
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 10,
                        height: 10,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.accentOrange,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Getting things ready',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink900,
                        ),
                      ),
                    ],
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
