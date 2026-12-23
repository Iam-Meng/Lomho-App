import '../model/account.dart';
import '../model/currency.dart';
import 'setting_service.dart';
import 'storage_service.dart';

class AccountService {
  final StorageService _storage;

  AccountService(this._storage);

  List<Account> getAll() => List.unmodifiable(_storage.accounts);

  Account createAccount(
    String name, {
    Map<Currency, int> openingBalance = const {},
    AccountType type = AccountType.bank,
    Currency currency = Currency.usd,
    bool isDefault = false,
  }) {
    final clean = _validName(name);
    _checkBalance(openingBalance);
    _checkNameFree(clean, exceptId: null);
    _checkCashFree(type);
    final account = Account(
      id: _storage.nextId(),
      name: clean,
      openingBalance: openingBalance,
      type: type,
      currency: currency,
    );
    _storage.accounts.add(account);
    _setDefault(account, isDefault);
    _storage.save();
    return account;
  }

  /// Changes everything the user can edit on an account.
  void updateAccount(
    String id, {
    required String name,
    required Map<Currency, int> balance,
    required AccountType type,
    required Currency currency,
    required bool isDefault,
  }) {
    final account = _storage.getAccount(id);
    _checkBalance(balance);
    if (type != AccountType.saving && _storage.hasGoal(id)) {
      throw StateError('An account with a saving goal must stay Saving');
    }
    // An account that is already Cash can stay Cash
    if (type != account.type) _checkCashFree(type);
    renameAccount(id, name);
    account.type = type;
    account.currency = currency;
    _setDefault(account, isDefault);
    for (final money in balance.keys) {
      // Adds only the difference between the new and the old balance
      account.addAmount(money, balance[money]! - account.balanceOf(money));
    }
    _storage.save();
  }

  /// Changes USD to KHR or KHR to USD, with the exchange rate of the app.
  /// The USD amount is in cents: 100 is 1 dollar.
  int convert(int amount, Currency from, Currency to) {
    if (from == to) return amount;
    if (from == Currency.usd) {
      return amount * SettingsService.exchangeRate ~/ 100;
    }
    // ~/ rounds down, so a transfer never creates extra money
    return amount * 100 ~/ SettingsService.exchangeRate;
  }

  /// Some $ and some ៛ together, changed to one currency.
  int convertBoth(int usd, int khr, Currency to) =>
      convert(usd, Currency.usd, to) + convert(khr, Currency.khr, to);

  /// Moves money to another account, or to the other currency of the
  /// same account. amount is in the currency the money leaves in.
  // shortcut: the balances change but no record is made, add one when the
  // Records screen can show transfers.
  void transfer({
    required String fromId,
    required String toId,
    required Currency fromCurrency,
    required Currency toCurrency,
    required int amount,
  }) {
    final from = _storage.getAccount(fromId);
    final to = _storage.getAccount(toId);
    if (from == to && fromCurrency == toCurrency) {
      throw StateError('Choose a different account or currency');
    }
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than zero');
    }
    if (amount > from.balanceOf(fromCurrency)) {
      throw StateError('Not enough balance');
    }
    final received = convert(amount, fromCurrency, toCurrency);
    if (received == 0) throw StateError('Amount is too small');
    from.addAmount(fromCurrency, -amount);
    to.addAmount(toCurrency, received);
    _storage.save();
  }

  void renameAccount(String id, String newName) {
    final account = _storage.getAccount(id);
    final clean = _validName(newName);
    _checkNameFree(clean, exceptId: id);
    account.name = clean;
    _storage.save();
  }

  void deleteAccount(String id) {
    final account = _storage.getAccount(id);
    if (account.hasRecords) {
      throw StateError('Cannot delete an account that has records');
    }
    if (_storage.hasGoal(id)) {
      throw StateError('Cannot delete an account that has a saving goal');
    }
    _storage.accounts.remove(account);
    _storage.save();
  }

  void deleteAllAccounts() {
    _storage.accounts.clear();
    _storage.save();
  }

  int getBalance(String id, Currency currency) =>
      _storage.getAccount(id).balanceOf(currency);

  /// All the $ or all the ៛ of every account, without saving accounts.
  int getSubtotal(Currency currency) {
    int total = 0;
    for (final account in _storage.accounts) {
      if (account.type == AccountType.saving) continue;
      total += account.balanceOf(currency);
    }
    return total;
  }

  /// The $ and the ៛ together, changed to one currency.
  int getTotalBalance(Currency currency) => convertBoth(
    getSubtotal(Currency.usd),
    getSubtotal(Currency.khr),
    currency,
  );

  bool get hasCashAccount =>
      _storage.accounts.any((account) => account.type == AccountType.cash);

  // Only one account can be the default one.
  void _setDefault(Account account, bool isDefault) {
    if (isDefault) {
      for (final other in _storage.accounts) {
        other.isDefault = false;
      }
    }
    account.isDefault = isDefault;
  }

  void _checkBalance(Map<Currency, int> balance) {
    for (final amount in balance.values) {
      if (amount < 0) throw ArgumentError('Balance cannot be negative');
    }
  }

  void _checkCashFree(AccountType type) {
    if (type == AccountType.cash && hasCashAccount) {
      throw StateError('Only one Cash account is allowed');
    }
  }

  String _validName(String name) {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError('Account name cannot be empty');
    return clean;
  }

  /// exceptId is the account we are editing: it can keep its own name.
  bool isNameTaken(String name, {String? exceptId}) {
    final clean = name.trim().toLowerCase();
    for (final account in _storage.accounts) {
      if (account.id != exceptId && account.name.toLowerCase() == clean) {
        return true;
      }
    }
    return false;
  }

  void _checkNameFree(String clean, {required String? exceptId}) {
    final taken = isNameTaken(clean, exceptId: exceptId);
    if (taken) throw StateError('Account name already exists');
  }
}
