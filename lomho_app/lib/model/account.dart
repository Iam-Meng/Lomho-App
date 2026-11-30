import 'currency.dart';
import 'money.dart';
import 'savings_goal.dart';

/// The 3 kinds of account.
enum AccountType { cash, bank, savings }

/// One account (Cash, ABA, ACLEDA, Savings).
/// Every account has two pockets: dollars and riels.
class Account {
  final String id;
  String name; // not final: the user can rename it
  final AccountType type;
  SavingsGoal? goal; // only Savings accounts have a goal

  // The two pockets. The _ makes them private:
  // other files can't change them directly, only through deposit/withdraw.
  int _usd; // in cents
  int _riel;

  Account({
    required this.id,
    required this.name,
    required this.type,
    this._usd = 0,
    this._riel = 0,
    this.goal,
  });

  /// How much is in one pocket.
  Money balanceOf(Currency currency) {
    if (currency == Currency.usd) {
      return Money(amount: _usd, currency: Currency.usd);
    } else {
      return Money(amount: _riel, currency: Currency.riel);
    }
  }

  /// Both pockets together, shown in one currency.
  Money totalIn(Currency currency, int rate) {
    Money dollars = balanceOf(Currency.usd).convertTo(currency, rate);
    Money riels = balanceOf(Currency.riel).convertTo(currency, rate);
    return dollars.add(riels);
  }

  /// True if the pocket has enough to pay this amount.
  bool canPay(Money money) {
    return balanceOf(money.currency).amount >= money.amount;
  }

  /// Puts money into the matching pocket.
  void deposit(Money money) {
    if (!money.isPositive()) {
      throw ArgumentError('Amount must be above 0');
    }
    if (money.currency == Currency.usd) {
      _usd = _usd + money.amount;
    } else {
      _riel = _riel + money.amount;
    }
  }

  /// Takes money out of the matching pocket. Never goes below 0.
  void withdraw(Money money) {
    if (!money.isPositive()) {
      throw ArgumentError('Amount must be above 0');
    }
    if (!canPay(money)) {
      throw StateError('Not enough ${money.currency.label} in $name');
    }
    if (money.currency == Currency.usd) {
      _usd = _usd - money.amount;
    } else {
      _riel = _riel - money.amount;
    }
  }

  /// Savings goal progress (0.0 to 1.0), or null if there is no goal.
  /// Counts BOTH pockets ($ and ៛), converted to the goal's currency.
  double? goalProgress(int rate) {
    if (goal == null) {
      return null;
    }
    Money saved = totalIn(goal!.target.currency, rate);
    return goal!.progress(saved);
  }
}
