import 'currency.dart';

enum AccountType { cash, bank, saving }

class Account {
  final String id;
  final String name;
  final AccountType type;

  // USD is stored in cents and KHR in whole riel to avoid floating-point rounding.
  final int usdBalanceCents;
  final int rielBalance;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    this.usdBalanceCents = 0,
    this.rielBalance = 0,
  });

  // Keep the stored balances separate; converting currencies requires an explicit rate.
  int balanceFor(Currency currency) {
    switch (currency) {
      case Currency.usd:
        return usdBalanceCents;
      case Currency.riel:
        return rielBalance;
    }
  }
}
