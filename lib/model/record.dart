import 'category.dart';
import 'currency.dart';

class MoneyRecord {
  final String id;
  final Category category;
  final Currency currency;
  final int amount;
  final DateTime date;
  final String note;

  const MoneyRecord({
    required this.id,
    required this.category,
    required this.currency,
    required this.amount,
    required this.date,
    this.note = '',
  });

  factory MoneyRecord.fromJson(Map<String, dynamic> json) => MoneyRecord(
    id: json['id'],
    category: findCategory(json['category']),
    currency: Currency.values.byName(json['currency']),
    amount: json['amount'],
    date: DateTime.parse(json['date']),
    note: json['note'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category.id,
    'currency': currency.name,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  RecordType get type => category.type;

  int get signedAmount => type == RecordType.income ? amount : -amount;
}
