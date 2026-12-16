import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_banner.dart';
import '../../core/widgets/travely_buttons.dart';
import '../../core/widgets/travely_logo.dart';
import '../../routes/app_routes.dart';
import 'auth_controller.dart';

/// Email & Password login screen aligned with PRD FR-01 and `travely-login.png`.
class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Scaffold(
      backgroundColor: AppColors.surfaceCream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.lg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: TravelyLogoIcon(size: 64)),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'TRAVELY',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.2,
                      color: AppColors.accentOrange,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'TRAVEL PHRASEBOOK',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Selamat datang kembali',
                    style: TextStyle(
                      fontSize: 28,
                      height: 34 / 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                      color: AppColors.ink900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Masuk untuk menyimpan frasa favoritmu.',
                    style: TextStyle(fontSize: 15, color: AppColors.mutedText),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'EMAIL ADDRESS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.ink950,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const Key('login_email_field'),
                    controller: controller.emailController,
                    style: TextStyle(
                      color: AppColors.ink900,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    cursorColor: AppColors.accentOrange,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: 'nama@email.com',
                      prefixIcon: Icon(Icons.alternate_email_rounded),
                      fillColor: AppColors.surfaceSoft,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'PASSWORD',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.ink950,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Obx(
                    () => TextField(
                      key: const Key('login_password_field'),
                      controller: controller.passwordController,
                      style: TextStyle(
                        color: AppColors.ink900,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      cursorColor: AppColors.accentOrange,
                      obscureText: controller.obscurePassword.value,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => controller.login(),
                      decoration: InputDecoration(
                        hintText: 'Masukkan kata sandi',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        fillColor: AppColors.surfaceSoft,
                        suffixIcon: TextButton(
                          key: const Key('login_password_toggle'),
                          onPressed: controller.togglePasswordVisibility,
                          child: Text(
                            controller.obscurePassword.value ? 'SHOW' : 'HIDE',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentOrange,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Obx(
                    () => Row(
                      children: [
                        Checkbox(
                          value: controller.rememberMe.value,
                          activeColor: AppColors.accentOrange,
                          checkColor: AppColors.ink900,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          onChanged: controller.toggleRememberMe,
                        ),
                        Text(
                          'Keep me signed in',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(() {
                    final err = controller.errorMessage.value;
                    if (err == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: StatusBanner.error(
                        title: 'Unable to log in',
                        message: err,
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.xs),
                  Obx(
                    () => TravelyPrimaryButton(
                      key: const Key('login_submit_button'),
                      label: 'Masuk',
                      isLoading: controller.isLoading.value,
                      onPressed: controller.login,
                    ),
                  ),
                  if (AppConfig.useMockBackend) ...[
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: TextButton(
                        key: const Key('login_demo_fill_button'),
                        onPressed: controller.fillDemoCredentials,
                        child: Text(
                          'Gunakan akun demo (traveler@travely.app)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentOrange,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Belum punya akun? ',
                          style: TextStyle(color: AppColors.mutedText),
                        ),
                        TextButton(
                          key: const Key('login_register_link'),
                          onPressed: () => Get.toNamed(Routes.register),
                          child: Text(
                            'Daftar',
                            style: TextStyle(
                              color: AppColors.accentOrange,
                              fontWeight: FontWeight.w800,
                            ),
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
      ),
    );
  }
}
