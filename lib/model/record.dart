import 'category.dart';
import 'currency.dart';

class MoneyRecord {
  final String id;
  final Category category;
  final Currency currency;
  final int amount;
  final DateTime date;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MoneyRecord({
    required this.id,
    required this.category,
    required this.currency,
    required this.amount,
    required this.date,
    this.note = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? date,
       updatedAt = updatedAt ?? createdAt ?? date;

  factory MoneyRecord.fromJson(
    Map<String, dynamic> json, {
    Iterable<Category> availableCategories = categories,
  }) {
    final date = DateTime.parse(json['date']);
    return MoneyRecord(
      id: json['id'],
      category: findCategory(json['category'], available: availableCategories),
      currency: Currency.values.byName(json['currency']),
      amount: json['amount'],
      date: date,
      note: json['note'],
      createdAt: json['createdAt'] == null
          ? date
          : DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] == null
          ? date
          : DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category.id,
    'currency': currency.name,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  RecordType get type => category.type;

  int get signedAmount => type == RecordType.income ? amount : -amount;
}
