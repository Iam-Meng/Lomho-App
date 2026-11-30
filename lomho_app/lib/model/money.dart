import 'currency.dart';

/// Money in cents ($12.50 = 1250) or riels. Int, not double, so math is exact.
class Money {
  final int amount;
  final Currency currency;

  /// Create money: amount in cents (for $) or riels (for ៛).
  Money({required this.amount, required this.currency});

  /// True when the amount is above 0.
  bool isPositive() {
    return amount > 0;
  }

  /// Adds another Money of the same currency.
  Money add(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Cannot add different currencies');
    }
    return Money(amount: amount + other.amount, currency: currency);
  }

  /// Subtracts another Money of the same currency.
  Money subtract(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Cannot subtract different currencies');
    }
    return Money(amount: amount - other.amount, currency: currency);
  }

  /// Converts to the other currency. rate = riels per dollar (4100).
  Money convertTo(Currency to, int rate) {
    if (to == currency) {
      return this;
    }
    // A rate of 0 would mean dividing by 0, so stop here with a clear error.
    if (rate <= 0) {
      throw ArgumentError('Exchange rate must be above 0');
    }
    if (to == Currency.usd) {
      // riels -> cents
      int cents = (amount * 100 / rate).round();
      return Money(amount: cents, currency: Currency.usd);
    } else {
      // cents -> riels
      int riels = (amount * rate / 100).round();
      return Money(amount: riels, currency: Currency.riel);
    }
  }
}
