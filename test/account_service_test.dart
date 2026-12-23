import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/service/account_service.dart';
import 'package:lomho_app/service/record_service.dart';
import 'package:lomho_app/service/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_data.dart';

void main() {
  late StorageService storage;
  late AccountService accounts;
  late RecordService records;
  late Account cash;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    accounts = AccountService(storage);
    records = RecordService(storage);
    cash = accounts.createAccount('Cash', openingBalance: openingMoney);
  });

  void spend(int amount, {Currency currency = Currency.usd}) =>
      records.addRecord(
        accountId: cash.id,
        category: food,
        currency: currency,
        amount: amount,
        date: day,
      );

  void earn(int amount, {DateTime? date}) => records.addRecord(
    accountId: cash.id,
    category: allowance,
    currency: Currency.usd,
    amount: amount,
    date: date ?? day,
  );

  int usd() => accounts.getBalance(cash.id, Currency.usd);

  group('AccountService', () {
    // Normal cases
    test('T01 create account trims the name', () {
      final account = accounts.createAccount('  Bank  ');
      expect(account.name, 'Bank');
      expect(accounts.getAll().length, 2);
    });
    // Invalid cases
    test('T02 create account with empty name fails', () {
      expect(() => accounts.createAccount('   '), throwsArgumentError);
    });
    // Invalid cases
    test('T03 duplicate name fails (ignoring case)', () {
      expect(() => accounts.createAccount('CASH'), throwsStateError);
    });
    test('an old second Cash account can still be edited', () {
      for (final id in ['a', 'b']) {
        storage.accounts.add(Account(id: id, name: id, type: AccountType.cash));
      }
      void update(String id, AccountType type) => accounts.updateAccount(
        id,
        name: 'New $id',
        balance: const {},
        type: type,
        currency: Currency.usd,
        isDefault: false,
      );
      update('b', AccountType.cash);
      expect(storage.getAccount('b').name, 'New b');
      // Changing to Cash is still refused
      expect(() => update(cash.id, AccountType.cash), throwsStateError);
    });

    test('only one Cash account can be created or selected', () {
      accounts.createAccount('Wallet', type: AccountType.cash);
      expect(
        () => accounts.createAccount('Pocket', type: AccountType.cash),
        throwsStateError,
      );
      final bank = accounts.createAccount('Bank');
      expect(
        () => accounts.updateAccount(
          bank.id,
          name: bank.name,
          balance: const {},
          type: AccountType.cash,
          currency: bank.currency,
          isDefault: false,
        ),
        throwsStateError,
      );
      expect(bank.type, AccountType.bank);
    });
    // Invalid cases
    test('T04 negative opening balance fails', () {
      expect(
        () => accounts.createAccount('Bad', openingBalance: {Currency.usd: -1}),
        throwsArgumentError,
      );
    });
    // Special cases
    test('T05 balance with no records equals opening balance', () {
      expect(usd(), 10000);
      expect(accounts.getBalance(cash.id, Currency.khr), 400000);
    });
    // Normal cases
    test('T06 delete account without records works', () {
      accounts.deleteAccount(cash.id);
      expect(accounts.getAll(), isEmpty);
    });
    // Invalid cases
    test('T07 delete account with records fails', () {
      spend(250);
      expect(() => accounts.deleteAccount(cash.id), throwsStateError);
    });
  });

  group('AccountService: update, default and transfer', () {
    late Account bank;

    setUp(() {
      bank = accounts.createAccount('ABA', isDefault: true);
    });

    void update({String name = 'Wallet', int usd = 500}) =>
        accounts.updateAccount(
          cash.id,
          name: name,
          balance: {Currency.usd: usd, Currency.khr: 0},
          type: AccountType.cash,
          currency: Currency.khr,
          isDefault: true,
        );

    void transfer(
      int amount, {
      String? toId,
      Currency from = Currency.usd,
      Currency to = Currency.usd,
    }) => accounts.transfer(
      fromId: cash.id,
      toId: toId ?? bank.id,
      fromCurrency: from,
      toCurrency: to,
      amount: amount,
    );

    // Normal cases
    test('T21 update changes every value', () {
      update();
      expect(cash.name, 'Wallet');
      expect(cash.type, AccountType.cash);
      expect(cash.currency, Currency.khr);
      expect(usd(), 500);
      expect(accounts.getBalance(cash.id, Currency.khr), 0);
    });
    // Special cases
    test('T22 only one account is the default', () {
      update();
      expect(cash.isDefault, true);
      expect(bank.isDefault, false);
    });
    // Special cases
    test('T23 update sets the balance even when there are records', () {
      spend(250);
      update(usd: 500);
      expect(usd(), 500);
    });
    // Invalid cases
    test('T24 a wrong update changes nothing', () {
      expect(() => update(name: 'aba'), throwsStateError);
      expect(() => update(name: ' '), throwsArgumentError);
      expect(() => update(usd: -1), throwsArgumentError);
      expect(cash.name, 'Cash');
      expect(usd(), 10000);
      expect(bank.isDefault, true);
    });
    // Normal cases
    test('T25 transfer updates both balances', () {
      transfer(2500);
      expect(usd(), 7500);
      expect(accounts.getBalance(bank.id, Currency.usd), 2500);
    });
    // Special cases
    test('T26 transfer of the whole balance is allowed', () {
      transfer(10000);
      expect(usd(), 0);
    });
    // Invalid cases
    test('T27 a wrong transfer changes nothing', () {
      expect(() => transfer(10001), throwsStateError);
      expect(() => transfer(0), throwsArgumentError);
      expect(() => transfer(100, toId: cash.id), throwsStateError);
      expect(usd(), 10000);
      expect(accounts.getBalance(bank.id, Currency.usd), 0);
    });
    // Normal cases
    test('T32 transfer USD to KHR in another account', () {
      transfer(1000, to: Currency.khr); // 10 dollars
      expect(usd(), 9000);
      expect(accounts.getBalance(bank.id, Currency.khr), 41000);
      expect(accounts.getBalance(bank.id, Currency.usd), 0);
    });
    // Special cases
    test('T33 transfer KHR to USD inside the same account', () {
      transfer(8200, toId: cash.id, from: Currency.khr);
      expect(accounts.getBalance(cash.id, Currency.khr), 391800);
      expect(usd(), 10200);
    });
    // Special cases
    test('T34 KHR to USD rounds down, and too small fails', () {
      expect(accounts.convert(81, Currency.khr, Currency.usd), 1);
      expect(() => transfer(40, from: Currency.khr), throwsStateError);
      expect(accounts.getBalance(cash.id, Currency.khr), 400000);
    });
    // Invalid cases
    test('T35 the balance is checked in the currency that leaves', () {
      expect(() => transfer(400001, from: Currency.khr), throwsStateError);
      expect(accounts.getBalance(cash.id, Currency.khr), 400000);
    });
    // Normal cases
    test('T28 delete all accounts', () {
      accounts.deleteAllAccounts();
      expect(accounts.getAll(), isEmpty);
    });
    // Normal cases
    test('T29 rename keeps the same account', () {
      accounts.renameAccount(cash.id, ' Pocket ');
      expect(cash.name, 'Pocket');
    });
    // Special cases
    test('T30 name is taken, but not by the account itself', () {
      expect(accounts.isNameTaken(' aba '), true);
      expect(accounts.isNameTaken('ABA', exceptId: bank.id), false);
      expect(accounts.isNameTaken('Wing'), false);
    });
  });

  group('Total balance', () {
    test('T36 adds both currencies, without saving accounts', () {
      accounts.deleteAllAccounts();
      expect(accounts.getTotalBalance(Currency.usd), 0);
      accounts.createAccount(
        'Wing',
        openingBalance: {Currency.usd: 1000, Currency.khr: 41000},
      );
      accounts.createAccount('Coins', openingBalance: {Currency.usd: 500});
      accounts.createAccount(
        'Future',
        type: AccountType.saving,
        openingBalance: {Currency.usd: 99900},
      );
      // 15 dollars + 41,000 riel (10 dollars)
      expect(accounts.getTotalBalance(Currency.usd), 2500);
      expect(accounts.getTotalBalance(Currency.khr), 102500);
      expect(accounts.getSubtotal(Currency.usd), 1500);
      expect(accounts.getSubtotal(Currency.khr), 41000);
    });
  });

  group('RecordService', () {
    // Normal cases
    test('T08 income increases and expense decreases balance', () {
      earn(1000);
      spend(250);
      expect(usd(), 10750);
    });
    // Invalid cases
    test('T09 zero amount fails', () {
      expect(() => spend(0), throwsArgumentError);
    });
    // Invalid cases
    test('T10 negative amount fails', () {
      expect(() => spend(-5), throwsArgumentError);
    });
    // Special cases
    test('T11 expense bigger than balance fails', () {
      expect(() => spend(10001), throwsStateError);
      expect(usd(), 10000);
    });
    // Special cases
    test('T12 expense exactly equal to balance is allowed', () {
      spend(10000);
      expect(usd(), 0);
    });
    // Special cases
    test('T13 currencies are never mixed', () {
      spend(4000, currency: Currency.khr);
      expect(usd(), 10000);
      expect(accounts.getBalance(cash.id, Currency.khr), 396000);
      expect(() => spend(10001), throwsStateError);
    });
    // Invalid cases
    test('T14 unknown account fails', () {
      expect(
        () => records.addRecord(
          accountId: 'nope',
          category: food,
          currency: Currency.usd,
          amount: 100,
          date: day,
        ),
        throwsArgumentError,
      );
    });
    // Special cases
    test('T15 deleting income that is already spent fails', () {
      earn(5000);
      spend(12000);
      final income = cash.records.first;
      expect(() => records.deleteRecord(cash.id, income.id), throwsStateError);
    });
    // Normal cases
    test('T16 deleting an expense restores the balance', () {
      spend(250);
      records.deleteRecord(cash.id, cash.records.first.id);
      expect(usd(), 10000);
    });
    // Special cases
    test('T17 month filter respects month boundaries', () {
      earn(100, date: DateTime(2026, 12, 31, 23, 59));
      earn(100, date: DateTime(2027, 1, 1));
      final december = records.getRecordsByMonth(cash.id, 2026, 12);
      expect(december.length, 1);
    });
  });
  group('Currency', () {
    // Normal cases
    test('T18 format USD shows 2 decimals', () {
      expect(Currency.usd.format(250), '\$2.50');
    });
    // Normal cases
    test('T19 format KHR shows no decimals', () {
      expect(Currency.khr.format(4000), '៛4,000');
    });
    // Normal cases
    test('T31 KHR has a comma every 3 numbers, and can be read back', () {
      expect(Currency.khr.formatNumber(100), '100');
      expect(Currency.khr.formatNumber(100000), '100,000');
      expect(Currency.khr.formatNumber(1000000), '1,000,000');
      expect(Currency.khr.parse('1,000,000'), 1000000);
      expect(Currency.usd.parse('12.5'), 1250);
      expect(Currency.usd.parse('.'), null);
    });
    // Special cases
    test('T20 toMinor rounds correctly (2.55 -> 255)', () {
      expect(Currency.usd.toMinor(2.55), 255);
    });
  });
}
