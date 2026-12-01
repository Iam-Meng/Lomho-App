import '../model/account.dart';
import '../model/currency.dart';
import '../model/money.dart';
import '../model/savings_goal.dart';
import 'storage_service.dart';

class AccountService {
  AccountService(this._storage);
  final StorageService _storage;
  static const int maxNameLength = 20;

  List<Account> get accounts => List.unmodifiable(_storage.accounts);

  // ---------------------------------------------------------------- create

  Account addAccount({
    required String name,
    required AccountType type,
    int usd = 0, // cents
    int riel = 0,
    SavingsGoal? goal,
  }) {
    final String cleanName = _checkName(name);
    if (usd < 0 || riel < 0) {
      throw ArgumentError('Balances cannot be negative');
    }
    if (goal != null) {
      _checkGoal(type, goal);
    }
    _checkNameIsFree(cleanName);

    final Account account = Account(
      id: _storage.newId('acc'),
      name: cleanName,
      type: type,
      goal: goal,
    );
    if (usd > 0) {
      account.deposit(Money(amount: usd, currency: Currency.usd));
    }
    if (riel > 0) {
      account.deposit(Money(amount: riel, currency: Currency.riel));
    }
    _storage.accounts.add(account);

    _storage.settings.defaultAccount ??= account;

    return account;
  }

  // ---------------------------------------------------------------- change

  void renameAccount(Account account, String name) {
    _checkOwned(account);
    final String cleanName = _checkName(name);
    _checkNameIsFree(cleanName, except: account);
    account.name = cleanName;
  }

  void setDefault(Account account) {
    _checkOwned(account);
    _storage.settings.defaultAccount = account;
  }

  void setGoal(Account account, SavingsGoal goal) {
    _checkOwned(account);
    _checkGoal(account.type, goal);
    account.goal = goal;
  }

  void removeGoal(Account account) {
    _checkOwned(account);
    account.goal = null;
  }

  // ---------------------------------------------------------------- delete

  // TODO: implement if wanted to delete account that has recorded in it.
  void deleteAccount(Account account) {
    _checkOwned(account);

    final bool hasRecords = _storage.records.any(
      (r) => r.account.id == account.id || r.toAccount?.id == account.id,
    );
    if (hasRecords) {
      throw StateError('${account.name} has records, so it cannot be deleted');
    }

    _storage.accounts.removeWhere((a) => a.id == account.id);

    if (_storage.settings.defaultAccount?.id == account.id) {
      _storage.settings.defaultAccount = _storage.accounts.isEmpty
          ? null
          : _storage.accounts.first;
    }
  }

  // ---------------------------------------------------------------- totals

  // All money held in one currency, across every account.
  Money held(Currency currency) {
    Money total = Money(amount: 0, currency: currency);
    for (final Account a in _storage.accounts) {
      total = total.add(a.balanceOf(currency));
    }
    return total;
  }

  // Everything the user owns, shown in one currency (uses the settings rate).
  Money netWorth(Currency currency) {
    final int rate = _storage.settings.exchangeRate;
    Money total = Money(amount: 0, currency: currency);
    for (final Account a in _storage.accounts) {
      total = total.add(a.totalIn(currency, rate));
    }
    return total;
  }

  // ------------------------------------------------------------ the checks

  // Returns the trimmed name, or throws ArgumentError.
  String _checkName(String name) {
    final String clean = name.trim();
    if (clean.isEmpty) {
      throw ArgumentError('Account name is required');
    }
    if (clean.length > maxNameLength) {
      throw ArgumentError(
        'Account name must be $maxNameLength characters or less',
      );
    }
    return clean;
  }

  // Names are unique, ignoring capitals ("cash" == "Cash").
  void _checkNameIsFree(String name, {Account? except}) {
    final String lower = name.toLowerCase();
    for (final Account a in _storage.accounts) {
      if (except != null && a.id == except.id) continue;
      if (a.name.toLowerCase() == lower) {
        throw StateError('An account called "$name" already exists');
      }
    }
  }

  void _checkGoal(AccountType type, SavingsGoal goal) {
    if (type != AccountType.savings) {
      throw ArgumentError('Only a Savings account can have a goal');
    }
    if (goal.name.trim().isEmpty) {
      throw ArgumentError('The goal needs a name');
    }
    if (!goal.target.isPositive()) {
      throw ArgumentError('The goal target must be above 0');
    }
  }

  void _checkOwned(Account account) {
    final bool owned = _storage.accounts.any((a) => a.id == account.id);
    if (!owned) {
      throw ArgumentError('This account does not belong to the user');
    }
  }
}
