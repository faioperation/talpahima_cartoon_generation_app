import 'package:shared_preferences/shared_preferences.dart';

class UserStorage {
  static const String _keyUserId = 'user_id';
  static String? _cachedUserId;

  static Future<String> getOrCreateUserId() async {
    if (_cachedUserId != null) {
      return _cachedUserId!;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? existingId = prefs.getString(_keyUserId);

    if (existingId != null) {
      _cachedUserId = existingId;
      return existingId;
    } else {
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String newId = "UID-$timestamp";

      await prefs.setString(_keyUserId, newId);

      _cachedUserId = newId;
      return newId;
    }
  }

  static Future<String?> getUserId() async {
    if (_cachedUserId != null) return _cachedUserId;

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? existingId = prefs.getString(_keyUserId);
    _cachedUserId = existingId;
    return existingId;
  }

  static Future<void> clearAllData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _cachedUserId = null;
  }
}
