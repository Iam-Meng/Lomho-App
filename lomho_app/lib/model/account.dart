import 'currency.dart';
import 'record.dart';

class Account {
  final String id;
  String name;
  final Map<Currency, int> openingBalance;
  final List<MoneyRecord> _records = [];

  Account({
    required this.id,
    required this.name,
    Map<Currency, int> openingBalance = const {},
  }) : openingBalance = Map.unmodifiable(openingBalance);

  List<MoneyRecord> get records => List.unmodifiable(_records);

  bool get hasRecords => _records.isNotEmpty;

  int balanceOf(Currency currency) {
    var balance = openingBalance[currency] ?? 0;
    for (final record in _records) {
      if (record.currency == currency) balance += record.signedAmount;
    }
    return balance;
  }

  void addRecord(MoneyRecord record) => _records.add(record);

  MoneyRecord findRecord(String recordId) => _records.firstWhere(
        (record) => record.id == recordId,
        orElse: () => throw ArgumentError('Record not found: $recordId'),
      );

  void removeRecord(String recordId) =>
      _records.removeWhere((record) => record.id == recordId);
}
