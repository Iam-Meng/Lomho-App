import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _firstKey = 'first_name';
  static const _lastKey = 'last_name';

  Future<void> saveName(String first, String last) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_firstKey, first);
    await prefs.setString(_lastKey, last);
  }

  /// Returns null if no name has been saved yet.
  Future<String?> loadFullName() async {
    final prefs = await SharedPreferences.getInstance();
    final first = prefs.getString(_firstKey);
    final last = prefs.getString(_lastKey);
    if (first == null || last == null) return null;
    return '$first $last';
  }
}
