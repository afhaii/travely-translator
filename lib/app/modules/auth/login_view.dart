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
                  const Text(
                    'Travely Translator',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: AppColors.ink900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Save your words for every next stop.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const Text(
                    'Welcome back.',
                    style: TextStyle(
                      fontSize: 30,
                      height: 34 / 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                      color: AppColors.ink900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Log in to keep favorites in sync.',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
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
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'you@example.com',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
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
                      obscureText: controller.obscurePassword.value,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => controller.login(),
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        suffixIcon: TextButton(
                          key: const Key('login_password_toggle'),
                          onPressed: controller.togglePasswordVisibility,
                          child: Text(
                            controller.obscurePassword.value ? 'SHOW' : 'HIDE',
                            style: const TextStyle(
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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          onChanged: controller.toggleRememberMe,
                        ),
                        const Text(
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
                      label: 'Log in',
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
                        child: const Text(
                          'Use demo account (traveler@travely.app)',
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
                        const Text(
                          'Belum punya akun? ',
                          style: TextStyle(color: AppColors.mutedText),
                        ),
                        TextButton(
                          key: const Key('login_register_link'),
                          onPressed: () => Get.toNamed(Routes.register),
                          child: const Text(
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
