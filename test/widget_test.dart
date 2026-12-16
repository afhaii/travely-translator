import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travely/app/bindings/initial_binding.dart';
import 'package:travely/app/data/models/user_model.dart';
import 'package:travely/app/data/services/favorite_service.dart';
import 'package:travely/app/data/services/ocr_service.dart';
import 'package:travely/app/data/services/token_storage.dart';
import 'package:travely/app/data/services/translator_service.dart';
import 'package:travely/app/data/services/tts_service.dart';
import 'package:travely/app/modules/auth/auth_controller.dart';
import 'package:travely/app/routes/app_routes.dart';
import 'package:travely/main.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  tearDown(() {
    Get.reset();
  });

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('SplashView centers brand logo and title horizontally', (
    tester,
  ) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      TravelyApp(
        initialRoute: Routes.splash,
        initialBinding: InitialBinding(
          favoriteService: LocalFavoriteService(seedStarterPhrases: false),
          translatorService: MockTranslatorService(),
          ocrService: MockOcrService(),
          ttsService: MockTtsService(),
        ),
      ),
    );
    await tester.pump();

    final titleCenter = tester.getCenter(find.text('Travely'));
    expect(titleCenter.dx, closeTo(195.0, 2.0));

    // Allow splash bootstrap timer to complete cleanly before widget disposal.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });

  testWidgets('TC-01 to TC-03: Login validation, error, and valid sign-in', (
    tester,
  ) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      TravelyApp(
        initialRoute: Routes.login,
        initialBinding: InitialBinding(
          favoriteService: LocalFavoriteService(seedStarterPhrases: false),
          translatorService: MockTranslatorService(),
          ocrService: MockOcrService(),
          ttsService: MockTtsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali'), findsOneWidget);

    // TC-03: Empty login validation
    await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Email and password are required.'), findsOneWidget);

    // TC-02: Wrong password rejected
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'traveler@travely.app',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'wrongpass',
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Invalid credentials'), findsOneWidget);

    // TC-01: Valid demo credentials navigate to Home Translator
    await tester.ensureVisible(find.byKey(const Key('login_demo_fill_button')));
    await tester.tap(find.byKey(const Key('login_demo_fill_button')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Translate a phrase'), findsOneWidget);
  });

  testWidgets('TC-06 to TC-08: Empty input validation and English -> Indonesian translation', (
    tester,
  ) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      TravelyApp(
        initialRoute: Routes.main,
        initialBinding: InitialBinding(
          favoriteService: LocalFavoriteService(seedStarterPhrases: false),
          translatorService: MockTranslatorService(),
          ocrService: MockOcrService(),
          ttsService: MockTtsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // TC-08: Empty input validation banner
    await tester.ensureVisible(find.byKey(const Key('translate_button')));
    await tester.tap(find.byKey(const Key('translate_button')));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to translate'), findsOneWidget);

    // TC-06 & TC-07: Translate phrase
    await tester.enterText(
      find.byKey(const Key('translator_input_field')),
      'Where is the nearest hotel?',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('translate_button')));
    await tester.tap(find.byKey(const Key('translate_button')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Your translation'), findsOneWidget);
    expect(find.text('Di mana hotel terdekat?'), findsOneWidget);
  });

  testWidgets('TC-11 to TC-15: OCR scan, edit text, and send to Translator', (
    tester,
  ) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      TravelyApp(
        initialRoute: Routes.main,
        initialBinding: InitialBinding(
          ocrService: MockOcrService(),
          translatorService: MockTranslatorService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_ocr_button')));
    await tester.pumpAndSettle();

    expect(find.text('Translate a sign.'), findsOneWidget);

    // Scan from camera
    await tester.ensureVisible(find.byKey(const Key('ocr_camera_button')));
    await tester.tap(find.byKey(const Key('ocr_camera_button')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Edit extracted text
    await tester.enterText(
      find.byKey(const Key('ocr_extracted_field')),
      'How much is this?',
    );
    await tester.pump();

    // Send to translator
    await tester.ensureVisible(find.byKey(const Key('ocr_translate_button')));
    await tester.tap(find.byKey(const Key('ocr_translate_button')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Berapa harganya ini?'), findsOneWidget);
  });

  testWidgets('TC-16 to TC-18: TTS playback and speed controls', (tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      TravelyApp(
        initialRoute: Routes.main,
        initialBinding: InitialBinding(
          translatorService: MockTranslatorService(),
          ocrService: MockOcrService(),
          ttsService: MockTtsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('translator_input_field')),
      'Where is the nearest hotel?',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('translate_button')));
    await tester.tap(find.byKey(const Key('translate_button')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('result_speak_button')));
    await tester.tap(find.byKey(const Key('result_speak_button')));
    await tester.pumpAndSettle();

    expect(find.text('Hear the\ntranslation.'), findsOneWidget);
    await tester.tap(find.text('1.25×'));
    await tester.pump();

    await tester.tap(find.byKey(const Key('tts_play_button')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('SPEAKING NOW'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('tts_stop_button')));
    await tester.tap(find.byKey(const Key('tts_stop_button')));
    await tester.pumpAndSettle();
    expect(find.text('READY TO SPEAK'), findsOneWidget);
  });

  testWidgets('TC-20 to TC-24 & FR-13: Favorites CRUD, search/filter, delete confirmation, and logout', (
    tester,
  ) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      TravelyApp(
        initialRoute: Routes.main,
        initialBinding: InitialBinding(
          favoriteService: LocalFavoriteService(seedStarterPhrases: false),
          translatorService: MockTranslatorService(),
          ocrService: MockOcrService(),
          ttsService: MockTtsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Seed active logged-in user for Favorites user_id ownership.
    final storage = Get.find<TokenStorage>();
    await storage.saveSession(
      token: 'test-token',
      user: const UserModel(
        id: 1,
        name: 'Ahmad Fikri',
        email: 'traveler@travely.app',
      ),
    );
    await Get.find<AuthController>().restoreSession();

    // Switch to Favorites tab -> Empty state
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Save your first phrase'), findsOneWidget);

    // Add favorite phrase
    await tester.tap(find.byKey(const Key('add_favorite_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('favorite_source_field')),
      'Where is the pharmacy?',
    );
    await tester.enterText(
      find.byKey(const Key('favorite_translated_field')),
      'Di mana apotek?',
    );
    await tester.ensureVisible(find.byKey(const Key('form_category_Emergency')));
    await tester.tap(find.byKey(const Key('form_category_Emergency')));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const Key('save_favorite_submit_button')),
    );
    await tester.tap(find.byKey(const Key('save_favorite_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Where is the pharmacy?'), findsOneWidget);
    expect(find.text('Di mana apotek?'), findsOneWidget);

    // Filter by category & search
    await tester.tap(find.byKey(const Key('category_chip_Hotel')));
    await tester.pumpAndSettle();
    expect(find.text('No matching phrases'), findsOneWidget);

    await tester.tap(find.byKey(const Key('category_chip_All')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('favorites_search_field')),
      'apotek',
    );
    await tester.pumpAndSettle();
    expect(find.text('Where is the pharmacy?'), findsOneWidget);

    // Clear search and edit phrase
    await tester.enterText(find.byKey(const Key('favorites_search_field')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('favorite_edit_1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('favorite_translated_field')),
      'Di mana apotek terdekat?',
    );
    await tester.ensureVisible(
      find.byKey(const Key('save_favorite_submit_button')),
    );
    await tester.tap(find.byKey(const Key('save_favorite_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Di mana apotek terdekat?'), findsOneWidget);

    // Delete with confirmation dialog
    await tester.tap(find.byKey(const Key('favorite_delete_1')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this favorite?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Save your first phrase'), findsOneWidget);

    // About & Logout
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.text('Ahmad Fikri Hidayat Al Islami'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('logout_button')));
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();
    expect(find.text('Log out of Travely?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Log out'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });
}
