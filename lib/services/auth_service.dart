import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _kIsLoggedIn = 'is_logged_in';
  static const String _kToken = 'auth_token';
  static const String _kUserJson = 'user_json';

  /// Returns true if the user is considered logged in.
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kIsLoggedIn) ?? false;
  }

  /// Set login state (use when user successfully logs in).
  static Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedIn, value);
  }

  /// Store auth token (if provided by API)
  static Future<void> setToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_kToken);
    } else {
      await prefs.setString(_kToken, token);
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kToken);
  }

  /// Store a small JSON blob for the current user
  static Future<void> setUserJson(String? json) async {
    final prefs = await SharedPreferences.getInstance();
    if (json == null) {
      await prefs.remove(_kUserJson);
    } else {
      await prefs.setString(_kUserJson, json);
    }
  }

  static Future<String?> getUserJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserJson);
  }

  /// Clears login state (use on logout).
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedIn, false);
    await prefs.remove(_kToken);
    await prefs.remove(_kUserJson);
  }
}
