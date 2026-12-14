import 'package:get/get.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  SplashController({
    required this._authService,
    this.splashDelay = const Duration(milliseconds: 900),
  });

  final AuthService _authService;
  final Duration splashDelay;

  @override
  void onReady() {
    super.onReady();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(splashDelay);
    final user = await _authService.getCurrentUser();
    if (user != null) {
      Get.offAllNamed(Routes.main);
    } else {
      Get.offAllNamed(Routes.login);
    }
  }
}
