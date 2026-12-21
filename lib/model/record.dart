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

  RecordType get type => category.type;

  int get signedAmount => type == RecordType.income ? amount : -amount;
}
