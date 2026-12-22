import 'package:shared_preferences/shared_preferences.dart';

import '../model/currency.dart';

class SettingsService {
  static const _firstKey = 'first_name';
  static const _lastKey = 'last_name';
  static const _currencyKey = 'default_currency';

  /// 1 US Dollar = 4100 Riel. This rate is fixed.
  static const int exchangeRate = 4100;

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

  /// Returns an empty text if no first name has been saved yet.
  Future<String> loadFirstName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_firstKey) ?? '';
  }

  /// Returns an empty text if no last name has been saved yet.
  Future<String> loadLastName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastKey) ?? '';
  }

  Future<void> saveCurrency(Currency currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency.name); // 'usd' or 'khr'
  }

  /// Returns USD if no currency has been chosen yet.
  Future<Currency> loadCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_currencyKey) == Currency.khr.name) {
      return Currency.khr;
    }
    return Currency.usd;
  }

  /// Removes everything the app has saved on this device.
  Future<void> deleteAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
