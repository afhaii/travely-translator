import 'package:get/get.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/register_controller.dart';
import '../modules/auth/register_view.dart';
import '../modules/favorites/favorite_form_view.dart';
import '../modules/main_nav/main_nav_controller.dart';
import '../modules/main_nav/main_nav_view.dart';
import '../modules/ocr/ocr_controller.dart';
import '../modules/ocr/ocr_view.dart';
import '../modules/splash/splash_controller.dart';
import '../modules/splash/splash_view.dart';
import '../modules/translator/language_selection_view.dart';
import '../modules/translator/translator_controller.dart';
import '../modules/favorites/favorites_controller.dart';
import '../modules/tts/tts_controller.dart';
import '../modules/tts/tts_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SplashController>(
          () => SplashController(authService: Get.find()),
        );
      }),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegisterView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<RegisterController>(
          () => RegisterController(authService: Get.find()),
        );
      }),
    ),
    GetPage(
      name: Routes.main,
      page: () => const MainNavView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<MainNavController>(() => MainNavController());
        Get.lazyPut<TranslatorController>(
          () => TranslatorController(translatorService: Get.find()),
        );
        Get.lazyPut<FavoritesController>(
          () => FavoritesController(
            favoriteService: Get.find(),
            authController: Get.find(),
          ),
        );
      }),
    ),
    GetPage(
      name: Routes.languageSelection,
      page: () => const LanguageSelectionView(),
    ),
    GetPage(
      name: Routes.ocr,
      page: () => const OcrView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<OcrController>(
          () => OcrController(
            ocrService: Get.find(),
            translatorService: Get.find(),
          ),
        );
      }),
    ),
    GetPage(
      name: Routes.tts,
      page: () => const TtsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<TtsController>(
          () => TtsController(ttsService: Get.find()),
        );
      }),
    ),
    GetPage(
      name: Routes.favoriteForm,
      page: () => const FavoriteFormView(),
    ),
  ];
}
