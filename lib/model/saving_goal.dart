import 'challenge.dart';
import 'currency.dart';

/// An amount the user wants to reach in one of their Saving accounts.
class SavingGoal {
  final String id;
  final String name;
  final String accountId;
  final Currency currency;
  final int target;
  final DateTime end;
  final String note;
  int? finishedSaved; // the money when the goal finished, null = not finished

  SavingGoal({
    required this.id,
    required this.name,
    required this.accountId,
    required this.currency,
    required this.target,
    required this.end,
    this.note = '',
    this.finishedSaved,
  });

  factory SavingGoal.fromJson(Map<String, dynamic> json) {
    final end = json['end']; // older data has no end
    return SavingGoal(
      id: json['id'],
      name: json['name'],
      accountId: json['account'],
      currency: Currency.values.byName(json['currency']),
      target: json['target'],
      end: end == null ? endOfMonth(DateTime.now()) : DateTime.parse(end),
      note: json['note'],
      finishedSaved: json['finishedSaved'], // older data has none
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'account': accountId,
    'currency': currency.name,
    'target': target,
    'end': end.toIso8601String(),
    'note': note,
    'finishedSaved': finishedSaved,
  };

  bool isOver(DateTime now) => now.isAfter(end);
}
