// Run explicitly with flutter test test/live_api.dart while Mulai.cmd is active.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travely/app/data/services/auth_service.dart';
import 'package:travely/app/data/services/favorite_service.dart';
import 'package:travely/app/data/services/token_storage.dart';

void main() {
  const port = int.fromEnvironment('TEST_API_PORT', defaultValue: 8080);
  const base = 'http://127.0.0.1:$port';
  test('Registration creates a usable session before login', () async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final storage = TokenStorage();
    final auth = ApiAuthService(tokenStorage: storage, baseUrl: base);
    final email =
        'flutter-${DateTime.now().microsecondsSinceEpoch}@example.test';
    final session = await auth.register(
      name: 'Demo Register',
      email: email,
      password: 'demo-${DateTime.now().microsecondsSinceEpoch}',
    );
    try {
      expect(session.user.email, email);
      expect(await storage.readToken(), session.token);
      expect((await auth.getCurrentUser())?.id, session.user.id);
      final service = ApiFavoriteService(tokenStorage: storage, baseUrl: base);
      expect(await service.getFavorites(userId: session.user.id), isEmpty);
    } finally {
      await auth.logout();
    }
    expect(await storage.readToken(), isNull);
  });

  test('Flutter clients against local CodeIgniter on $port', () async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final storage = TokenStorage();
    final auth = ApiAuthService(tokenStorage: storage, baseUrl: base);
    final favorites = ApiFavoriteService(tokenStorage: storage, baseUrl: base);
    final session = await auth.login(
      email: 'nurradit@travely.app',
      password: 'travely123',
    );
    final uid = session.user.id;
    try {
      expect((await auth.getCurrentUser())?.id, uid);
      final phrase = await favorites.createFavorite(
        userId: uid,
        sourceText: 'Where is the station?',
        translatedText: '駅はどこですか？',
        sourceLanguage: 'English',
        targetLanguage: 'Japanese',
        category: 'Transportation',
      );
      try {
        expect(phrase.userId, uid);
        expect(phrase.translatedText, '駅はどこですか？');
        expect(
          (await favorites.getFavorites(userId: uid))
              .any((p) => p.id == phrase.id),
          isTrue,
        );
        await favorites.updateFavorite(
          userId: uid,
          id: phrase.id,
          sourceText: phrase.sourceText,
          translatedText: phrase.translatedText,
          sourceLanguage: 'English',
          targetLanguage: 'Japanese',
          category: 'General',
        );
        expect(
          (await favorites.getFavoriteById(
            userId: uid,
            id: phrase.id,
          )).category,
          'General',
        );
      } finally {
        await favorites.deleteFavorite(userId: uid, id: phrase.id);
      }
      expect(
        (await favorites.getFavorites(userId: uid))
            .any((p) => p.id == phrase.id),
        isFalse,
      );
    } finally {
      await auth.logout();
    }
    expect(await storage.readToken(), isNull);
  });
}
