import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../models/favorite_phrase.dart';
import 'app_exception.dart';
import 'token_storage.dart';

/// Favorite phrases CRUD contract matching PRD Section 9.2 (`/api/favorites/*`).
abstract class FavoriteService {
  Future<List<FavoritePhrase>> getFavorites({required int userId});

  Future<FavoritePhrase> getFavoriteById({
    required int userId,
    required int id,
  });

  Future<FavoritePhrase> createFavorite({
    required int userId,
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String category,
  });

  Future<FavoritePhrase> updateFavorite({
    required int userId,
    required int id,
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String category,
  });

  Future<void> deleteFavorite({required int userId, required int id});
}

/// CodeIgniter 4 REST API client for Favorite Phrases CRUD.
class ApiFavoriteService implements FavoriteService {
  ApiFavoriteService({
    required TokenStorage tokenStorage,
    http.Client? client,
    String? baseUrl,
  })  : _tokenStorage = tokenStorage,
        _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  final TokenStorage _tokenStorage;
  final http.Client _client;
  final String _baseUrl;

  Future<Map<String, String>> _authHeaders() async {
    final token = await _tokenStorage.readToken();
    if (token == null) {
      throw const UnauthorizedException();
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<List<FavoritePhrase>> getFavorites({required int userId}) async {
    try {
      final headers = await _authHeaders();
      final response = await _client
          .get(Uri.parse('$_baseUrl/api/favorites'), headers: headers)
          .timeout(AppConfig.apiTimeout);

      _throwIfError(response);
      final decoded = jsonDecode(response.body);
      final list = decoded is Map<String, dynamic>
          ? (decoded['data'] as List<dynamic>? ?? [])
          : (decoded as List<dynamic>? ?? []);

      return list
          .whereType<Map<String, dynamic>>()
          .map(FavoritePhrase.fromJson)
          .toList();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<FavoritePhrase> getFavoriteById({
    required int userId,
    required int id,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await _client
          .get(Uri.parse('$_baseUrl/api/favorites/$id'), headers: headers)
          .timeout(AppConfig.apiTimeout);

      _throwIfError(response);
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = (decoded['data'] as Map<String, dynamic>?) ?? decoded;
      return FavoritePhrase.fromJson(data);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<FavoritePhrase> createFavorite({
    required int userId,
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String category,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/api/favorites'),
            headers: headers,
            body: jsonEncode({
              'source_text': sourceText.trim(),
              'translated_text': translatedText.trim(),
              'source_language': sourceLanguage,
              'target_language': targetLanguage,
              'category': category,
            }),
          )
          .timeout(AppConfig.apiTimeout);

      _throwIfError(response);
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = (decoded['data'] as Map<String, dynamic>?) ?? decoded;
      return FavoritePhrase.fromJson(data);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<FavoritePhrase> updateFavorite({
    required int userId,
    required int id,
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String category,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await _client
          .put(
            Uri.parse('$_baseUrl/api/favorites/$id'),
            headers: headers,
            body: jsonEncode({
              'source_text': sourceText.trim(),
              'translated_text': translatedText.trim(),
              'source_language': sourceLanguage,
              'target_language': targetLanguage,
              'category': category,
            }),
          )
          .timeout(AppConfig.apiTimeout);

      _throwIfError(response);
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = (decoded['data'] as Map<String, dynamic>?) ?? decoded;
      return FavoritePhrase.fromJson(data);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<void> deleteFavorite({required int userId, required int id}) async {
    try {
      final headers = await _authHeaders();
      final response = await _client
          .delete(Uri.parse('$_baseUrl/api/favorites/$id'), headers: headers)
          .timeout(AppConfig.apiTimeout);

      _throwIfError(response);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  void _throwIfError(http.Response response) {
    if (response.statusCode == 401) {
      throw const UnauthorizedException();
    }
    if (response.statusCode == 403) {
      throw const AppException('You do not have access to this phrase.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Request failed (HTTP ${response.statusCode}).';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] is String) {
          message = decoded['message'] as String;
        }
      } catch (_) {}
      throw AppException(message);
    }
  }
}

/// Persistent per-user local CRUD store for offline UI development and testing.
class LocalFavoriteService implements FavoriteService {
  LocalFavoriteService({this.seedStarterPhrases = true});

  final bool seedStarterPhrases;

  String _storageKey(int userId) => 'travely_favorites_user_$userId';
  String _seededKey(int userId) => 'travely_favorites_seeded_$userId';

  Future<List<FavoritePhrase>> _loadAll(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final alreadySeeded = prefs.getBool(_seededKey(userId)) ?? false;
    final raw = prefs.getString(_storageKey(userId));

    if (raw == null && !alreadySeeded && seedStarterPhrases && userId == 1) {
      final starter = _defaultPhrases(userId);
      await _saveAll(userId, starter);
      await prefs.setBool(_seededKey(userId), true);
      return starter;
    }

    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(FavoritePhrase.fromJson)
        .toList();
  }

  Future<void> _saveAll(int userId, List<FavoritePhrase> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seededKey(userId), true);
    await prefs.setString(
      _storageKey(userId),
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<List<FavoritePhrase>> getFavorites({required int userId}) async {
    final items = await _loadAll(userId);
    items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items;
  }

  @override
  Future<FavoritePhrase> getFavoriteById({
    required int userId,
    required int id,
  }) async {
    final items = await _loadAll(userId);
    return items.firstWhere(
      (item) => item.id == id && item.userId == userId,
      orElse: () => throw const AppException('Favorite phrase not found.'),
    );
  }

  @override
  Future<FavoritePhrase> createFavorite({
    required int userId,
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String category,
  }) async {
    final items = await _loadAll(userId);
    final nextId = items.isEmpty
        ? 1
        : items.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    final now = DateTime.now();
    final created = FavoritePhrase(
      id: nextId,
      userId: userId,
      sourceText: sourceText.trim(),
      translatedText: translatedText.trim(),
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      category: category,
      createdAt: now,
      updatedAt: now,
    );
    items.insert(0, created);
    await _saveAll(userId, items);
    return created;
  }

  @override
  Future<FavoritePhrase> updateFavorite({
    required int userId,
    required int id,
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String category,
  }) async {
    final items = await _loadAll(userId);
    final index = items.indexWhere((e) => e.id == id && e.userId == userId);
    if (index == -1) {
      throw const AppException('Favorite phrase not found.');
    }
    final updated = items[index].copyWith(
      sourceText: sourceText.trim(),
      translatedText: translatedText.trim(),
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      category: category,
      updatedAt: DateTime.now(),
    );
    items[index] = updated;
    await _saveAll(userId, items);
    return updated;
  }

  @override
  Future<void> deleteFavorite({required int userId, required int id}) async {
    final items = await _loadAll(userId);
    final before = items.length;
    items.removeWhere((e) => e.id == id && e.userId == userId);
    if (items.length == before) {
      throw const AppException('Favorite phrase not found.');
    }
    await _saveAll(userId, items);
  }

  static List<FavoritePhrase> _defaultPhrases(int userId) {
    final now = DateTime.now();
    return [
      FavoritePhrase(
        id: 1,
        userId: userId,
        sourceText: 'Where is the nearest hotel?',
        translatedText: 'Di mana hotel terdekat?',
        sourceLanguage: 'English',
        targetLanguage: 'Indonesian',
        category: 'Hotel',
        createdAt: now.subtract(const Duration(minutes: 5)),
        updatedAt: now.subtract(const Duration(minutes: 5)),
      ),
      FavoritePhrase(
        id: 2,
        userId: userId,
        sourceText: 'A table for two, please.',
        translatedText: 'Meja untuk dua orang, ya.',
        sourceLanguage: 'English',
        targetLanguage: 'Indonesian',
        category: 'Restaurant',
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
    ];
  }
}
