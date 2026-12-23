import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/account.dart';
import '../model/category.dart';
import '../model/challenge.dart';
import '../model/saving_goal.dart';

class StorageService {
  static const _dataKey = 'lomho_data';

  final List<Account> accounts = [];
  final List<Challenge> challenges = [];
  final List<SavingGoal> goals = [];
  final List<Category> customCategories = [];
  int _counter = 0;

  String nextId() => '${++_counter}';

  List<Category> getAllCategories() =>
      List.unmodifiable([...categories, ...customCategories]);

  Account getAccount(String id) => accounts.firstWhere(
    (account) => account.id == id,
    orElse: () => throw ArgumentError('Account not found: $id'),
  );

  bool hasGoal(String accountId, {String? exceptId}) {
    for (final goal in goals) {
      if (goal.accountId == accountId && goal.id != exceptId) return true;
    }
    return false;
  }

  void deleteAllCategories() {
    customCategories.clear();
    save();
  }

  /// Writes everything on the device as one JSON text.
  /// The services call this after every change.
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();

    final List<Map<String, dynamic>> accountList = [];
    for (final account in accounts) {
      accountList.add(account.toJson());
    }
    final List<Map<String, dynamic>> challengeList = [];
    for (final challenge in challenges) {
      challengeList.add(challenge.toJson());
    }
    final List<Map<String, dynamic>> goalList = [];
    for (final goal in goals) {
      goalList.add(goal.toJson());
    }
    final List<Map<String, dynamic>> categoryList = [];
    for (final category in customCategories) {
      categoryList.add(category.toJson());
    }

    final data = {
      'counter': _counter, // so a new id never repeats an old one
      'accounts': accountList,
      'challenges': challengeList,
      'goals': goalList,
      'categories': categoryList,
    };
    await prefs.setString(_dataKey, jsonEncode(data));
  }

  /// Reads everything back. Called once, when the app starts.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_dataKey);
    if (text == null) return; // nothing saved yet

    final data = jsonDecode(text);
    _counter = data['counter'];
    customCategories.clear();
    for (final json in data['categories'] ?? []) {
      customCategories.add(Category.fromJson(json));
    }
    final availableCategories = getAllCategories();
    accounts.clear();
    for (final json in data['accounts']) {
      accounts.add(
        Account.fromJson(json, availableCategories: availableCategories),
      );
    }
    challenges.clear();
    for (final json in data['challenges']) {
      challenges.add(
        Challenge.fromJson(json, availableCategories: availableCategories),
      );
    }
    goals.clear();
    // Data saved before goals existed has no 'goals'
    for (final json in data['goals'] ?? []) {
      goals.add(SavingGoal.fromJson(json));
    }
  }
}
