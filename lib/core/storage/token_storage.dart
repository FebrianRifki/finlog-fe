import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:finlog_fe/data/models/user_model.dart';

class TokenStorage {
  TokenStorage._();

  static final TokenStorage instance = TokenStorage._();

  static const String _tokenKey = 'finlog_token';
  static const String _userKey = 'finlog_user';

  SharedPreferences? _preferences;
  String? _token;

  String? get token => _token;

  Future<void> init() async {
    _preferences ??= await SharedPreferences.getInstance();
    _token = _preferences?.getString(_tokenKey);
  }

  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    _token = token;
    await _preferences?.setString(_tokenKey, token);
    await saveUser(user);
  }

  Future<void> saveUser(UserModel user) async {
    await _preferences?.setString(_userKey, jsonEncode(user.toJson()));
  }

  UserModel? readCachedUser() {
    final raw = _preferences?.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> clear() async {
    _token = null;
    await _preferences?.remove(_tokenKey);
    await _preferences?.remove(_userKey);
  }
}
