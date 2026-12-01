import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/model/money.dart';
import 'package:lomho_app/model/savings_goal.dart';
import 'package:lomho_app/service/account_service.dart';
import 'package:lomho_app/service/storage_service.dart';

/// The 4 sample accounts from our design:
///   Cash     $45.20 and ៛63,000   (added first, so it is the default)
///   ABA      $150
///   ACLEDA   ៛120,000
///   Savings  $60 towards a $500 laptop
StorageService sampleStorage() {
  final storage = StorageService();
  final service = AccountService(storage);

  service.addAccount(
    name: 'Cash',
    type: AccountType.cash,
    usd: 4520,
    riel: 63000,
  );
  service.addAccount(name: 'ABA', type: AccountType.bank, usd: 15000);
  service.addAccount(name: 'ACLEDA', type: AccountType.bank, riel: 120000);
  service.addAccount(
    name: 'Savings',
    type: AccountType.savings,
    usd: 6000,
    goal: SavingsGoal(
      name: 'New laptop',
      target: Money(amount: 50000, currency: Currency.usd),
    ),
  );
  return storage;
}

Account accountNamed(StorageService storage, String name) {
  return storage.accounts.firstWhere((a) => a.name == name);
}
