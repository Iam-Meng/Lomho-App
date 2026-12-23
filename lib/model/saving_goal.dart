import 'challenge.dart';
import 'currency.dart';

/// An amount the user wants to reach in one of their Saving accounts.
class SavingGoal {
  final String id;
  final String name;
  final String accountId;
  final Currency currency;
  final int target;
  final DateTime start;
  final DateTime end;
  final String note;
  int? finishedSaved; // the money when the goal finished, null = not finished

  SavingGoal({
    required this.id,
    required this.name,
    required this.accountId,
    required this.currency,
    required this.target,
    required this.start,
    required this.end,
    this.note = '',
    this.finishedSaved,
  });

  factory SavingGoal.fromJson(Map<String, dynamic> json) {
    // Older data has no end or no start, so we use the first day of a month
    final now = DateTime.now();
    final end = json['end'] == null
        ? endOfMonth(now)
        : DateTime.parse(json['end']);
    final start = json['start'];
    final first = end.isBefore(now) ? end : now;
    return SavingGoal(
      id: json['id'],
      name: json['name'],
      accountId: json['account'],
      currency: Currency.values.byName(json['currency']),
      target: json['target'],
      start: start == null
          ? DateTime(first.year, first.month)
          : DateTime.parse(start),
      end: end,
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
    'start': start.toIso8601String(),
    'end': end.toIso8601String(),
    'note': note,
    'finishedSaved': finishedSaved,
  };

  bool isOver(DateTime now) => now.isAfter(end);

  bool isUpcoming(DateTime now) => now.isBefore(start);
}
