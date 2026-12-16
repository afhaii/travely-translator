import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_banner.dart';
import '../../core/widgets/travely_buttons.dart';
import '../../core/widgets/travely_logo.dart';
import 'register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Scaffold(
      backgroundColor: AppColors.surfaceCream,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCream,
        leading: IconButton(
          tooltip: 'Kembali ke login',
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: TravelyLogoIcon(size: 58)),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Mulai perjalananmu',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Buat akun untuk menyimpan frasa favorit.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: AppColors.mutedText),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _fieldLabel('NAMA'),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const Key('register_name_field'),
                    controller: controller.nameController,
                    style: _inputTextStyle,
                    cursorColor: AppColors.accentOrange,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: 'Nama lengkap',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      fillColor: AppColors.surfaceSoft,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _fieldLabel('EMAIL'),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const Key('register_email_field'),
                    controller: controller.emailController,
                    style: _inputTextStyle,
                    cursorColor: AppColors.accentOrange,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: 'nama@email.com',
                      prefixIcon: const Icon(Icons.alternate_email_rounded),
                      fillColor: AppColors.surfaceSoft,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _fieldLabel('KATA SANDI'),
                  const SizedBox(height: AppSpacing.xs),
                  Obx(
                    () => TextField(
                      key: const Key('register_password_field'),
                      controller: controller.passwordController,
                      style: _inputTextStyle,
                      cursorColor: AppColors.accentOrange,
                      obscureText: controller.obscurePassword.value,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: 'Minimal 8 karakter',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        fillColor: AppColors.surfaceSoft,
                        suffixIcon: IconButton(
                          tooltip: controller.obscurePassword.value
                              ? 'Tampilkan kata sandi'
                              : 'Sembunyikan kata sandi',
                          onPressed: () => controller.obscurePassword.toggle(),
                          icon: Icon(
                            controller.obscurePassword.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _fieldLabel('ULANGI KATA SANDI'),
                  const SizedBox(height: AppSpacing.xs),
                  Obx(
                    () => TextField(
                      key: const Key('register_confirm_password_field'),
                      controller: controller.confirmPasswordController,
                      style: _inputTextStyle,
                      cursorColor: AppColors.accentOrange,
                      obscureText: controller.obscureConfirmation.value,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => controller.register(),
                      decoration: InputDecoration(
                        hintText: 'Masukkan ulang kata sandi',
                        prefixIcon: const Icon(Icons.lock_reset_rounded),
                        fillColor: AppColors.surfaceSoft,
                        suffixIcon: IconButton(
                          tooltip: controller.obscureConfirmation.value
                              ? 'Tampilkan kata sandi'
                              : 'Sembunyikan kata sandi',
                          onPressed: () =>
                              controller.obscureConfirmation.toggle(),
                          icon: Icon(
                            controller.obscureConfirmation.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Obx(() {
                    final error = controller.errorMessage.value;
                    if (error == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: StatusBanner.error(
                        title: 'Belum bisa mendaftar',
                        message: error,
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.lg),
                  Obx(
                    () => TravelyPrimaryButton(
                      key: const Key('register_submit_button'),
                      label: 'Buat akun',
                      isLoading: controller.isLoading.value,
                      onPressed: controller.register,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Sudah punya akun? ',
                          style: TextStyle(color: AppColors.mutedText),
                        ),
                        TextButton(
                          key: const Key('register_login_link'),
                          onPressed: Get.back,
                          child: Text(
                            'Masuk',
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

  Widget _fieldLabel(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
      color: AppColors.ink950,
    ),
  );

  TextStyle get _inputTextStyle => TextStyle(
    color: AppColors.ink900,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
}
