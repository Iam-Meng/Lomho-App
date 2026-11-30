import 'money.dart';

/// The goal of a Savings account, example: "New laptop: $500 by 30 Jun 2027".
class SavingsGoal {
  final String name;
  final Money target;
  final DateTime? byDate; // optional: can be null (no deadline)

  SavingsGoal({required this.name, required this.target, this.byDate});

  /// How much is done, from 0.0 (0%) to 1.0 (100%).
  /// saved = what the Savings account holds now.
  double progress(Money saved) {
    if (saved.currency != target.currency) {
      throw ArgumentError('Saved money must be in the goal currency');
    }
    if (target.amount <= 0 || saved.amount <= 0) {
      return 0;
    }
    double result = saved.amount / target.amount;
    if (result > 1) {
      return 1; // saved more than the target: still 100%
    }
    return result;
  }
}
