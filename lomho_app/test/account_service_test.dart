import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/service/account_service.dart';
import 'package:lomho_app/service/record_service.dart';
import 'package:lomho_app/service/storage_service.dart';

import 'test_data.dart';

void main() {
  late StorageService storage;
  late AccountService accounts;
  late RecordService records;
  late Account cash;

  setUp(() {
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
    test('T01 create account trims the name', () {
      final account = accounts.createAccount('  Bank  ');
      expect(account.name, 'Bank');
      expect(accounts.getAll().length, 2);
    });

    test('T02 create account with empty name fails', () {
      expect(() => accounts.createAccount('   '), throwsArgumentError);
    });

    test('T03 duplicate name fails (ignoring case)', () {
      expect(() => accounts.createAccount('CASH'), throwsStateError);
    });

    test('T04 negative opening balance fails', () {
      expect(
        () => accounts.createAccount('Bad', openingBalance: {Currency.usd: -1}),
        throwsArgumentError,
      );
    });

    test('T05 balance with no records equals opening balance', () {
      expect(usd(), 10000);
      expect(accounts.getBalance(cash.id, Currency.khr), 400000);
    });

    test('T06 delete account without records works', () {
      accounts.deleteAccount(cash.id);
      expect(accounts.getAll(), isEmpty);
    });

    test('T07 delete account with records fails', () {
      spend(250);
      expect(() => accounts.deleteAccount(cash.id), throwsStateError);
    });
  });

  group('RecordService', () {
    test('T08 income increases and expense decreases balance', () {
      earn(1000);
      spend(250);
      expect(usd(), 10750);
    });

    test('T09 zero amount fails', () {
      expect(() => spend(0), throwsArgumentError);
    });

    test('T10 negative amount fails', () {
      expect(() => spend(-5), throwsArgumentError);
    });

    test('T11 expense bigger than balance fails', () {
      expect(() => spend(10001), throwsStateError);
      expect(usd(), 10000);
    });

    test('T12 expense exactly equal to balance is allowed', () {
      spend(10000);
      expect(usd(), 0);
    });

    test('T13 currencies are never mixed', () {
      spend(4000, currency: Currency.khr);
      expect(usd(), 10000);
      expect(accounts.getBalance(cash.id, Currency.khr), 396000);
      expect(() => spend(10001), throwsStateError);
    });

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

    test('T15 deleting income that is already spent fails', () {
      earn(5000);
      spend(12000);
      final income = cash.records.first;
      expect(() => records.deleteRecord(cash.id, income.id), throwsStateError);
    });

    test('T16 deleting an expense restores the balance', () {
      spend(250);
      records.deleteRecord(cash.id, cash.records.first.id);
      expect(usd(), 10000);
    });

    test('T17 month filter respects month boundaries', () {
      earn(100, date: DateTime(2026, 12, 31, 23, 59));
      earn(100, date: DateTime(2027, 1, 1));
      final december = records.getRecordsByMonth(cash.id, 2026, 12);
      expect(december.length, 1);
    });
  });

  group('Currency', () {
    test('T18 format USD shows 2 decimals', () {
      expect(Currency.usd.format(250), '\$2.50');
    });

    test('T19 format KHR shows no decimals', () {
      expect(Currency.khr.format(4000), '៛4000');
    });

    test('T20 toMinor rounds correctly (2.55 -> 255)', () {
      expect(Currency.usd.toMinor(2.55), 255);
    });
  });
}
