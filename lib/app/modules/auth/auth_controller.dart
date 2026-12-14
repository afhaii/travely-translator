import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/user_model.dart';
import '../../data/services/app_exception.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  AuthController({required this._authService});

  final AuthService _authService;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool rememberMe = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    restoreSession();
  }

  Future<void> restoreSession() async {
    currentUser.value = await _authService.getCurrentUser();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? true;
  }

  String? validateInputs() {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      return 'Email and password are required.';
    }
    if (!GetUtils.isEmail(email)) {
      return 'Enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  Future<bool> login() async {
    errorMessage.value = null;
    final validation = validateInputs();
    if (validation != null) {
      errorMessage.value = validation;
      return false;
    }

    isLoading.value = true;
    try {
      final session = await _authService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      currentUser.value = session.user;
      passwordController.clear();
      Get.offAllNamed(Routes.main);
      return true;
    } on AppException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Unable to log in right now. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    currentUser.value = null;
    errorMessage.value = null;
    Get.offAllNamed(Routes.login);
  }

  void fillDemoCredentials() {
    emailController.text = MockAuthService.demoEmail;
    passwordController.text = MockAuthService.demoPassword;
    errorMessage.value = null;
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
