import 'category.dart';
import 'currency.dart';
import 'record.dart';

enum AccountType {
  bank('Bank Account'),
  cash('Cash'),
  saving('Saving');

  final String label; // the text shown on the screen

  const AccountType(this.label);
}

class Account {
  final String id;
  String name;
  AccountType type;
  Currency currency; // the currency this account uses most
  bool isDefault;
  final Map<Currency, int> openingBalance;
  final List<MoneyRecord> _records = [];

  Account({
    required this.id,
    required this.name,
    this.type = AccountType.bank,
    this.currency = Currency.usd,
    this.isDefault = false,
    Map<Currency, int> openingBalance = const {},
  }) : openingBalance = Map.of(openingBalance);

  factory Account.fromJson(
    Map<String, dynamic> json, {
    Iterable<Category> availableCategories = categories,
  }) {
    final account = Account(
      id: json['id'],
      name: json['name'],
      type: AccountType.values.byName(json['type']),
      currency: Currency.values.byName(json['currency']),
      isDefault: json['isDefault'],
      openingBalance: {Currency.usd: json['usd'], Currency.khr: json['khr']},
    );
    for (final record in json['records']) {
      account.addRecord(
        MoneyRecord.fromJson(record, availableCategories: availableCategories),
      );
    }
    return account;
  }

  Map<String, dynamic> toJson() {
    final List<Map<String, dynamic>> recordList = [];
    for (final record in _records) {
      recordList.add(record.toJson());
    }
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'currency': currency.name,
      'isDefault': isDefault,
      'usd': openingBalance[Currency.usd] ?? 0,
      'khr': openingBalance[Currency.khr] ?? 0,
      'records': recordList,
    };
  }

  List<MoneyRecord> get records => List.unmodifiable(_records);

  bool get hasRecords => _records.isNotEmpty;

  int balanceOf(Currency currency) {
    var balance = openingBalance[currency] ?? 0;
    for (final record in _records) {
      if (record.currency == currency) balance += record.signedAmount;
    }
    return balance;
  }

  /// Adds money without a record. A negative amount removes money.
  void addAmount(Currency currency, int amount) {
    openingBalance[currency] = (openingBalance[currency] ?? 0) + amount;
  }

  void addRecord(MoneyRecord record) => _records.add(record);

  MoneyRecord findRecord(String recordId) => _records.firstWhere(
    (record) => record.id == recordId,
    orElse: () => throw ArgumentError('Record not found: $recordId'),
  );

  void removeRecord(String recordId) =>
      _records.removeWhere((record) => record.id == recordId);
}
