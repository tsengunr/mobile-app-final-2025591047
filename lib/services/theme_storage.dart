import 'package:shared_preferences/shared_preferences.dart';

class ThemeStorage {
  static const String _key = 'dark_mode';

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_key) ?? false;
  }

  Future<void> saveDarkMode(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();

    final success = await prefs.setBool(_key, isDarkMode);

    if (!success) {
      await prefs.reload();
      throw Exception('Failed to save theme preference');
    }
  }
}
