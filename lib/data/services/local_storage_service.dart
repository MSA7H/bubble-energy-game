import 'package:shared_preferences/shared_preferences.dart';

/// Thin stateless wrapper around SharedPreferences for cross-platform storage.
class LocalStorageService {
  const LocalStorageService();

  Future<String?> readString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<bool> writeString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(key, value);
  }

  Future<bool> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.remove(key);
  }
}
