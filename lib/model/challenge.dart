import 'category.dart';
import 'currency.dart';

enum ChallengeStatus {
  upcoming('Upcoming'), // the start is later than now
  ongoing('Ongoing'),
  completed('Completed'),
  failed('Failed');

  final String label; // the text shown on the screen

  const ChallengeStatus(this.label);
}

/// The last minute of the month, the first choice for the end of a challenge.
DateTime endOfMonth(DateTime date) =>
    // Day 0 of the next month is the last day of this month
    DateTime(date.year, date.month + 1, 0, 23, 59);

/// A spending limit for one category, from the start to the end.
class Challenge {
  final String id;
  final String name;
  final Category category;
  final Currency currency;
  final int limit;
  final DateTime start;
  final DateTime end;
  final String note;
  int? completedSpent;

  Challenge({
    required this.id,
    required this.name,
    required this.category,
    required this.currency,
    required this.limit,
    required this.start,
    required this.end,
    this.note = '',
    this.completedSpent,
  });

  factory Challenge.fromJson(
    Map<String, dynamic> json, {
    Iterable<Category> availableCategories = categories,
  }) {
    final category = findCategory(
      json['category'],
      available: availableCategories,
    );
    // Older data has a month, and no start, end, name or note
    final start = DateTime.parse(json['start'] ?? json['month']);
    final end = json['end'];
    return Challenge(
      id: json['id'],
      name: json['name'] ?? category.name,
      category: category,
      currency: Currency.values.byName(json['currency']),
      limit: json['limit'],
      start: start,
      end: end == null ? endOfMonth(start) : DateTime.parse(end),
      note: json['note'] ?? '',
      completedSpent: json['completedSpent'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category.id,
    'currency': currency.name,
    'limit': limit,
    'start': start.toIso8601String(),
    'end': end.toIso8601String(),
    'note': note,
    'completedSpent': completedSpent,
  };

  bool isOver(DateTime now) => now.isAfter(end);

  bool isUpcoming(DateTime now) => now.isBefore(start);
}
