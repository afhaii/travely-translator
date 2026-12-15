import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travely/app/data/models/favorite_phrase.dart';
import 'package:travely/app/data/models/user_model.dart';
import 'package:travely/app/data/services/app_exception.dart';
import 'package:travely/app/data/services/auth_service.dart';
import 'package:travely/app/data/services/favorite_service.dart';
import 'package:travely/app/data/services/token_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('LocalFavoriteService CRUD & User Isolation', () {
    test('creates, reads, updates, and deletes favorites per user', () async {
      final service = LocalFavoriteService(seedStarterPhrases: false);

      final created = await service.createFavorite(
        userId: 1,
        sourceText: 'Where is the exit?',
        translatedText: 'Di mana pintu keluar?',
        sourceLanguage: 'English',
        targetLanguage: 'Indonesian',
        category: 'Transportation',
      );
      expect(created.id, 1);
      expect(created.category, 'Transportation');

      final user1Items = await service.getFavorites(userId: 1);
      expect(user1Items, hasLength(1));

      // TC-25: Another user cannot see user 1 favorites.
      final user2Items = await service.getFavorites(userId: 2);
      expect(user2Items, isEmpty);

      final updated = await service.updateFavorite(
        userId: 1,
        id: created.id,
        sourceText: 'Where is the north exit?',
        translatedText: 'Di mana pintu keluar utara?',
        sourceLanguage: 'English',
        targetLanguage: 'Indonesian',
        category: 'Emergency',
      );
      expect(updated.category, 'Emergency');
      expect(updated.sourceText, 'Where is the north exit?');

      await service.deleteFavorite(userId: 1, id: created.id);
      final afterDelete = await service.getFavorites(userId: 1);
      expect(afterDelete, isEmpty);
    });
  });

  group('ApiAuthService & ApiFavoriteService HTTP contracts', () {
    test('ApiAuthService sends login request and stores token', () async {
      final storage = TokenStorage();
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/auth/login');
        expect(request.method, 'POST');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['email'], 'traveler@travely.app');
        return http.Response(
          jsonEncode({
            'data': {
              'token': 'jwt-123',
              'user': {
                'id': 7,
                'name': 'Fikri',
                'email': 'traveler@travely.app',
              },
            },
          }),
          200,
        );
      });

      final auth = ApiAuthService(
        tokenStorage: storage,
        client: mockClient,
        baseUrl: 'https://api.travely.test',
      );

      final session = await auth.login(
        email: 'traveler@travely.app',
        password: 'secret',
      );
      expect(session.token, 'jwt-123');
      expect(session.user.id, 7);
      expect(await storage.readToken(), 'jwt-123');
    });

    test('ApiFavoriteService sends Bearer token and throws UnauthorizedException on 401', () async {
      final storage = TokenStorage();
      await storage.saveSession(
        token: 'expired-token',
        user: const UserModel(id: 1, name: 'Fikri', email: 'a@b.com'),
      );

      final mockClient = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer expired-token');
        return http.Response(jsonEncode({'message': 'Token expired'}), 401);
      });

      final api = ApiFavoriteService(
        tokenStorage: storage,
        client: mockClient,
        baseUrl: 'https://api.travely.test',
      );

      expect(
        () => api.getFavorites(userId: 1),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('FavoritePhrase parses PRD category fallback safely', () {
      final phrase = FavoritePhrase.fromJson({
        'id': '3',
        'user_id': '1',
        'source_text': 'Help!',
        'translated_text': 'Tolong!',
        'source_language': 'English',
        'target_language': 'Indonesian',
        'category': 'UnknownCategory',
      });
      expect(phrase.id, 3);
      expect(phrase.userId, 1);
      expect(phrase.category, FavoriteCategories.values.first);
    });
  });
}
