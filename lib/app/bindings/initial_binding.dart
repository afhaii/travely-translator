import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../core/config/app_config.dart';
import '../core/theme/theme_controller.dart';
import '../data/services/auth_service.dart';
import '../data/services/favorite_service.dart';
import '../data/services/ocr_service.dart';
import '../data/services/token_storage.dart';
import '../data/services/translator_service.dart';
import '../data/services/tts_service.dart';
import '../modules/auth/auth_controller.dart';
import '../data/services/google_mlkit_translator_service.dart';
import '../data/services/google_mlkit_ocr_service.dart';

/// Registers app-wide services and persistent auth controller.
///
/// Swap mock implementations here when integrating Erge's ML Kit services
/// or switching [AppConfig.useMockBackend] to Nurradit's CI4 API.
class InitialBinding extends Bindings {
  InitialBinding({
    this.authService,
    this.favoriteService,
    this.translatorService,
    this.ocrService,
    this.ttsService,
  });

  final AuthService? authService;
  final FavoriteService? favoriteService;
  final TranslatorService? translatorService;
  final OcrService? ocrService;
  final TtsService? ttsService;

  @override
  void dependencies() {
    Get.put<ThemeController>(ThemeController(), permanent: true);
    final tokenStorage = Get.put<TokenStorage>(TokenStorage(), permanent: true);

    final resolvedAuth =
        authService ??
        (AppConfig.useMockBackend
            ? MockAuthService(tokenStorage: tokenStorage)
            : ApiAuthService(tokenStorage: tokenStorage));
    Get.put<AuthService>(resolvedAuth, permanent: true);

    final supportsMlKit =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final shouldUseMockMl = AppConfig.useMockMl || !supportsMlKit;

    final resolvedTranslator =
        translatorService ??
        (shouldUseMockMl
            ? MockTranslatorService()
            : GoogleMlKitTranslatorService());

    Get.put<TranslatorService>(resolvedTranslator, permanent: true);

    final resolvedFavorites =
        favoriteService ??
        (AppConfig.useMockBackend
            ? LocalFavoriteService()
            : ApiFavoriteService(tokenStorage: tokenStorage));
    Get.put<FavoriteService>(resolvedFavorites, permanent: true);

    final resolvedOcr =
        ocrService ??
        (shouldUseMockMl ? MockOcrService() : GoogleMlKitOcrService());
    Get.put<OcrService>(resolvedOcr, permanent: true);
    Get.put<TtsService>(ttsService ?? FlutterTtsService(), permanent: true);

    Get.put<AuthController>(
      AuthController(authService: Get.find()),
      permanent: true,
    );
  }
}
