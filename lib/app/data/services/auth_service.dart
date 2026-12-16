import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';
import '../models/user_model.dart';
import 'app_exception.dart';
import 'token_storage.dart';

class AuthSession {
  const AuthSession({required this.token, required this.user});
  final String token;
  final UserModel user;
}

/// Authentication service contract matching PRD Section 9.1 (`/api/auth/*`).
abstract class AuthService {
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<UserModel?> getCurrentUser();
}

/// CodeIgniter 4 REST API client for authentication.
class ApiAuthService implements AuthService {
  ApiAuthService({
    required this._tokenStorage,
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  final TokenStorage _tokenStorage;
  final http.Client _client;
  final String _baseUrl;

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/api/auth/register'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name.trim(),
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(AppConfig.apiTimeout);

      final body = _decodeMap(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = (body['data'] as Map<String, dynamic>?) ?? body;
        final token = (data['token'] as String?) ?? '';
        final userMap = (data['user'] as Map<String, dynamic>?) ?? data;
        if (token.isEmpty) {
          throw const AppException('Invalid registration response.');
        }
        final user = UserModel.fromJson(userMap);
        await _tokenStorage.saveSession(token: token, user: user);
        return AuthSession(token: token, user: user);
      }

      if (response.statusCode == 409 || response.statusCode == 422) {
        throw AppException(
          (body['message'] as String?) ?? 'Email is already registered.',
        );
      }

      throw AppException(
        (body['message'] as String?) ??
            'Registration failed (HTTP ${response.statusCode}).',
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/api/auth/login'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(AppConfig.apiTimeout);

      final body = _decodeMap(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = (body['data'] as Map<String, dynamic>?) ?? body;
        final token = (data['token'] as String?) ?? '';
        final userMap = (data['user'] as Map<String, dynamic>?) ?? data;
        if (token.isEmpty) {
          throw const AppException('Invalid authentication response.');
        }
        final user = UserModel.fromJson(userMap);
        await _tokenStorage.saveSession(token: token, user: user);
        return AuthSession(token: token, user: user);
      }

      if (response.statusCode == 401 || response.statusCode == 422) {
        throw AppException(
          (body['message'] as String?) ?? 'Invalid email or password.',
        );
      }

      throw AppException(
        (body['message'] as String?) ??
            'Login failed (HTTP ${response.statusCode}).',
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<void> logout() async {
    final token = await _tokenStorage.readToken();
    try {
      if (token != null) {
        await _client
            .post(
              Uri.parse('$_baseUrl/api/auth/logout'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
            )
            .timeout(AppConfig.apiTimeout);
      }
    } catch (_) {
      // Clear local session regardless of server reachability.
    } finally {
      await _tokenStorage.clear();
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final token = await _tokenStorage.readToken();
    if (token == null) return null;

    try {
      final response = await _client
          .get(
            Uri.parse('$_baseUrl/api/auth/me'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode == 401) {
        await _tokenStorage.clear();
        return null;
      }

      if (response.statusCode == 200) {
        final body = _decodeMap(response.body);
        final data = (body['data'] as Map<String, dynamic>?) ?? body;
        final user = UserModel.fromJson(data);
        await _tokenStorage.saveSession(token: token, user: user);
        return user;
      }
    } catch (_) {
      // Fallback to cached user if API is temporarily offline during splash.
      return _tokenStorage.readUser();
    }
    return _tokenStorage.readUser();
  }

  Map<String, dynamic> _decodeMap(String source) {
    if (source.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(source);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }
}

/// Offline-capable mock authentication service used before CI4 backend wiring.
class MockAuthService implements AuthService {
  MockAuthService({required this._tokenStorage});

  final TokenStorage _tokenStorage;

  static final Map<String, ({String password, UserModel user})> _accounts = {};
  static int _nextUserId = 3;

  static const String demoEmail = 'traveler@travely.app';
  static const String demoPassword = 'travely123';

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == demoEmail ||
        normalizedEmail == 'erge@travely.app' ||
        _accounts.containsKey(normalizedEmail)) {
      throw const AppException('Email is already registered.');
    }

    final now = DateTime.now();
    final user = UserModel(
      id: _nextUserId++,
      name: name.trim(),
      email: normalizedEmail,
      createdAt: now,
      updatedAt: now,
    );
    _accounts[normalizedEmail] = (password: password, user: user);
    final session = AuthSession(
      token: 'mock-jwt-token-user-${user.id}',
      user: user,
    );
    await _tokenStorage.saveSession(token: session.token, user: user);
    return session;
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final normalized = email.trim().toLowerCase();

    if (normalized == demoEmail && password == demoPassword) {
      final user = UserModel(
        id: 1,
        name: 'Ahmad Fikri',
        email: demoEmail,
        createdAt: DateTime.now(),
      );
      const token = 'mock-jwt-token-user-1';
      await _tokenStorage.saveSession(token: token, user: user);
      return AuthSession(token: token, user: user);
    }

    if (normalized == 'erge@travely.app' && password == demoPassword) {
      final user = UserModel(
        id: 2,
        name: 'Muhammad Erge',
        email: normalized,
        createdAt: DateTime.now(),
      );
      const token = 'mock-jwt-token-user-2';
      await _tokenStorage.saveSession(token: token, user: user);
      return AuthSession(token: token, user: user);
    }

    final registeredAccount = _accounts[normalized];
    if (registeredAccount != null &&
        registeredAccount.password == password) {
      final session = AuthSession(
        token: 'mock-jwt-token-user-${registeredAccount.user.id}',
        user: registeredAccount.user,
      );
      await _tokenStorage.saveSession(token: session.token, user: session.user);
      return session;
    }

    throw const AppException(
      'Invalid credentials. Try traveler@travely.app / travely123.',
    );
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clear();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final token = await _tokenStorage.readToken();
    if (token == null) return null;
    return _tokenStorage.readUser();
  }
}
