import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class TokenStorage {
  static const _vault = FlutterSecureStorage();
  static const _key = 'travely_session_v2';

  // Never reuse an unverified legacy token. Existing users sign in once.
  Future<void> _removeLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in ['travely_auth_token', 'travely_auth_user']) {
      if (prefs.containsKey(key)) await prefs.remove(key);
    }
  }

  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    await _removeLegacy();
    await _vault.write(
      key: _key,
      value: jsonEncode({'token': token, 'user': user.toJson()}),
    );
  }

  Future<Map<String, dynamic>?> _read() async {
    await _removeLegacy();
    final raw = await _vault.read(key: _key);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw);
      if (data is Map<String, dynamic> &&
          data['token'] is String &&
          (data['token'] as String).isNotEmpty &&
          data['user'] is Map<String, dynamic>) {
        return data;
      }
    } on FormatException {
      // Discard corrupted records.
    }
    await clear();
    return null;
  }

  Future<String?> readToken() async => (await _read())?['token'] as String?;

  Future<UserModel?> readUser() async {
    final data = await _read();
    return data == null ? null : UserModel.fromJson(data['user']);
  }

  Future<void> clear() async {
    await _vault.delete(key: _key);
    await _removeLegacy();
  }
}
