import '../model/account.dart';
import '../model/category.dart';
import '../model/challenge.dart';
import '../model/money_record.dart';
import '../model/user_settings.dart';

// TODO: (Saving to disk can be added here later without touching the services.)
class StorageService {
  final List<Account> accounts = [];
  final List<Category> categories = [...expenseCategories, ...incomeCategories];
  final List<MoneyRecord> records = [];
  final List<Challenge> challenges = [];
  final UserSettings settings = UserSettings();

  int _lastId = 0;

  String newId(String prefix) {
    _lastId = _lastId + 1;
    return '$prefix$_lastId';
  }
}
