import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/app_exception.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';
import 'auth_controller.dart';

class RegisterController extends GetxController {
  RegisterController({required this.authService});

  final AuthService authService;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirmation = true.obs;
  final errorMessage = RxnString();

  String? _validate() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (name.length < 2) return 'Nama minimal terdiri dari 2 karakter.';
    if (!GetUtils.isEmail(email)) return 'Masukkan alamat email yang valid.';
    if (password.length < 8) return 'Kata sandi minimal 8 karakter.';
    if (password != confirmPasswordController.text) {
      return 'Konfirmasi kata sandi belum cocok.';
    }
    return null;
  }

  Future<bool> register() async {
    errorMessage.value = _validate();
    if (errorMessage.value != null) return false;

    isLoading.value = true;
    try {
      final session = await authService.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      Get.find<AuthController>().currentUser.value = session.user;
      Get.offAllNamed(Routes.main);
      return true;
    } on AppException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Pendaftaran gagal. Silakan coba lagi.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
