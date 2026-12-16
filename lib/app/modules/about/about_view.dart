import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../core/widgets/travely_buttons.dart';
import '../../core/widgets/travely_logo.dart';
import '../../core/theme/theme_controller.dart';
import '../auth/auth_controller.dart';

/// About & Account screen matching `About — Team.png` and PRD FR-12 / FR-13.
class AboutView extends StatelessWidget {
  const AboutView({super.key});

  static const List<({String name, String role})> _team = [
    (
      name: 'Muhammad Erge Fakhreza Nasution',
      role: 'ML Kit & Translator Logic',
    ),
    (name: 'Muhammad Nurradit Fatahillah', role: 'Backend REST API & Database'),
    (
      name: 'Ahmad Fikri Hidayat Al Islami',
      role: 'Flutter UI, Favorites CRUD, Testing & Docs',
    ),
  ];

  static const List<String> _technologies = [
    'Flutter & Dart',
    'GetX',
    'Google ML Kit',
    'CodeIgniter 4',
    'MySQL',
    'Device TTS',
  ];

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    final authController = Get.find<AuthController>();
    final themeController = Get.find<ThemeController>();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TravelyHeaderBar(
              title: 'About Travely',
              subtitle: 'A pocket guide for the words between here and there.',
            ),
            const SizedBox(height: AppSpacing.md),
            Obx(() {
              final darkMode = themeController.isDark.value;
              return Material(
                color: AppColors.surfaceWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.lgAll,
                  side: BorderSide(color: AppColors.surfaceBorder),
                ),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  key: const Key('theme_mode_switch'),
                  value: darkMode,
                  activeThumbColor: AppColors.accentOrange,
                  onChanged: themeController.setDarkMode,
                  secondary: Icon(
                    darkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    color: AppColors.accentOrange,
                  ),
                  title: Text(darkMode ? 'Tema gelap' : 'Tema terang'),
                  subtitle: Text(
                    darkMode
                        ? 'Latar hitam dengan aksen jingga'
                        : 'Latar putih dengan aksen jingga',
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.lg),
            const TravelyLogoIcon(size: 56),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Travely\nTranslator',
              style: TextStyle(
                fontSize: 32,
                height: 36 / 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
                color: AppColors.ink900,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Translate a phrase, keep moving.',
              style: TextStyle(fontSize: 15, color: AppColors.mutedText),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Built for real travel moments',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink900,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Travely uses automatic language detection, on-device translation, OCR text capture, and Text-to-Speech to help travelers ask, understand, and save essential phrases.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 21 / 14,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      AppConfig.appVersion,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Project team',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink900,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ..._team.map(
              (member) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs + 2),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm + 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: AppRadius.mdAll,
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        member.role,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Technology stack',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink900,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _technologies
                  .map(
                    (tech) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Text(
                        tech,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink950,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Obx(() {
              final user = authController.currentUser.value;
              return Container(
                width: double.infinity,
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
                      'ACCOUNT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user?.name ?? 'Traveler',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                    ),
                    Text(
                      user?.email ?? 'Not signed in',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TravelySoftButton(
                      key: const Key('logout_button'),
                      icon: Icons.logout_rounded,
                      label: 'Log out',
                      backgroundColor: AppColors.statusErrorSoft,
                      foregroundColor: AppColors.statusError,
                      onPressed: () async {
                        final confirmed = await TravelyConfirmationDialog.show(
                          context,
                          title: 'Log out of Travely?',
                          description: 'You will need to sign in again to sync your favorite phrases.',
                          confirmLabel: 'Log out',
                          footnote: null,
                        );
                        if (confirmed) {
                          await authController.logout();
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
