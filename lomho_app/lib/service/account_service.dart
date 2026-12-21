import '../model/account.dart';
import '../model/currency.dart';
import 'storage_service.dart';

class AccountService {
  final StorageService _storage;

  AccountService(this._storage);

  List<Account> getAll() => List.unmodifiable(_storage.accounts);

  Account createAccount(
    String name, {
    Map<Currency, int> openingBalance = const {},
  }) {
    final clean = _validName(name);
    if (openingBalance.values.any((value) => value < 0)) {
      throw ArgumentError('Opening balance cannot be negative');
    }
    _checkNameFree(clean, exceptId: null);
    final account = Account(
      id: _storage.nextId(),
      name: clean,
      openingBalance: openingBalance,
    );
    _storage.accounts.add(account);
    return account;
  }

  void renameAccount(String id, String newName) {
    final account = _storage.getAccount(id);
    final clean = _validName(newName);
    _checkNameFree(clean, exceptId: id);
    account.name = clean;
  }

  void deleteAccount(String id) {
    final account = _storage.getAccount(id);
    if (account.hasRecords) {
      throw StateError('Cannot delete an account that has records');
    }
    _storage.accounts.remove(account);
  }

  int getBalance(String id, Currency currency) =>
      _storage.getAccount(id).balanceOf(currency);

  String _validName(String name) {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError('Account name cannot be empty');
    return clean;
  }

  void _checkNameFree(String clean, {required String? exceptId}) {
    final taken = _storage.accounts.any(
      (account) =>
          account.id != exceptId &&
          account.name.toLowerCase() == clean.toLowerCase(),
    );
    if (taken) throw StateError('Account name already exists');
  }
}
