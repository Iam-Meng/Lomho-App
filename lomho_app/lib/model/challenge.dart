import 'account.dart';
import 'category.dart';
import 'currency.dart';
import 'money.dart';
import 'money_record.dart';

// TODO: Delete and Change later

/// Where a challenge is now.
enum ChallengeStatus { running, finished, failed }

/// The medal at the end. Gold <= 25% of the limit spent, Silver <= 50%,
/// Bronze <= 75%, none <= 100%. Over 100% the challenge fails.
enum Medal { gold, silver, bronze, none }

/// A spend-less challenge on one category,
/// e.g. "No game top-ups: $20 limit, 1-30 Nov, all accounts".
class Challenge {
  final String id;
  final String name;
  final Category category;
  final Money limit;
  final List<Account> accounts; // empty list = all accounts count
  final DateTime start; // first day
  final DateTime end; // last day (included)
  ChallengeStatus status; // not final: it changes when the challenge ends
  Medal? medal; // null while running, or when failed

  Challenge({
    required this.id,
    required this.name,
    required this.category,
    required this.limit,
    required this.start,
    required this.end,
    this.accounts = const [],
    this.status = ChallengeStatus.running,
    this.medal,
  });

  /// The challenge's currency is the currency of its limit.
  Currency currency() {
    return limit.currency;
  }

  bool isRunning() {
    return status == ChallengeStatus.running;
  }

  /// How many days it lasts, e.g. 7 for one week.
  int lengthInDays() {
    return _dateOnly(end).difference(_dateOnly(start)).inDays + 1;
  }

  /// True if spending from this account counts.
  bool watches(Account account) {
    if (accounts.isEmpty) {
      return true; // no accounts picked = all accounts
    }
    for (Account a in accounts) {
      if (a.id == account.id) {
        return true;
      }
    }
    return false;
  }

  /// True if the day is between start and end (both included).
  bool isActiveOn(DateTime day) {
    DateTime d = _dateOnly(day);
    if (d.isBefore(_dateOnly(start))) {
      return false;
    }
    if (d.isAfter(_dateOnly(end))) {
      return false;
    }
    return true;
  }

  /// True if the two periods share at least one day.
  /// Used to stop two challenges on the same category at the same time.
  bool overlaps(DateTime otherStart, DateTime otherEnd) {
    if (_dateOnly(otherStart).isAfter(_dateOnly(end))) {
      return false; // the other one starts after this one ends
    }
    if (_dateOnly(otherEnd).isBefore(_dateOnly(start))) {
      return false; // the other one ends before this one starts
    }
    return true;
  }

  /// True if this ONE record counts towards the challenge:
  /// an expense, same category, a watched account, inside the period.
  bool matches(MoneyRecord record) {
    if (!record.isExpense()) {
      return false; // income and transfers never count
    }
    if (record.category == null || record.category!.id != category.id) {
      return false;
    }
    if (!watches(record.account)) {
      return false;
    }
    return isActiveOn(record.dateTime);
  }

  /// Total spent so far on this challenge, in the challenge's currency.
  /// Only records that match() count.
  Money spent(List<MoneyRecord> records) {
    int total = 0;
    for (MoneyRecord r in records) {
      if (matches(r)) {
        total = total + r.amountIn(currency()).amount;
      }
    }
    return Money(amount: total, currency: currency());
  }

  /// The medal you would get if the challenge ended now.
  /// null = already over the limit (it would fail).
  Medal? paceMedal(Money spent) {
    if (limit.amount <= 0) {
      return null;
    }
    double used = spent.amount / limit.amount;
    if (used > 1) {
      return null;
    }
    if (used <= 0.25) {
      return Medal.gold;
    }
    if (used <= 0.5) {
      return Medal.silver;
    }
    if (used <= 0.75) {
      return Medal.bronze;
    }
    return Medal.none;
  }

  /// Removes the time: 8 Nov 2026 21:12 -> 8 Nov 2026 00:00.
  /// So we compare days only.
  DateTime _dateOnly(DateTime d) {
    return DateTime(d.year, d.month, d.day);
  }
}
