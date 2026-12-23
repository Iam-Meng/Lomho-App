import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/model/category.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/model/record_filter.dart';
import 'package:lomho_app/service/account_service.dart';
import 'package:lomho_app/service/record_service.dart';
import 'package:lomho_app/service/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_data.dart' show food;

void main() {
  late AccountService accounts;
  late RecordService records;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    accounts = AccountService(storage);
    records = RecordService(storage);
  });

  test('the total of a month converts only once', () {
    final cash = accounts.createAccount(
      'Cash',
      openingBalance: const {Currency.usd: 5000, Currency.khr: 5000},
    );
    final day = DateTime(2026, 12, 1);
    void spend(Currency currency, int amount) => records.addRecord(
      accountId: cash.id,
      category: food,
      currency: currency,
      amount: amount,
      date: day,
    );
    spend(Currency.usd, 100);
    spend(Currency.khr, 30); // less than 1 cent
    spend(Currency.khr, 30); // together they are 1 cent
    int total(RecordType type, RecordFilter filter) =>
        records.getMonthTotal(type, day, filter, Currency.usd);

    expect(total(RecordType.expense, const RecordFilter()), 101);
    expect(total(RecordType.income, const RecordFilter()), 0);
    expect(total(RecordType.expense, const RecordFilter(currency: 'USD')), 100);
  });

  test('editing a record can move it to another account', () {
    final source = accounts.createAccount(
      'Source',
      openingBalance: const {Currency.usd: 5000},
    );
    final destination = accounts.createAccount(
      'Destination',
      openingBalance: const {Currency.usd: 10000},
    );
    final record = records.addRecord(
      accountId: source.id,
      category: food,
      currency: Currency.usd,
      amount: 1000,
      date: DateTime(2026, 12, 1),
    );

    records.updateRecord(
      fromAccountId: source.id,
      recordId: record.id,
      accountId: destination.id,
      category: food,
      currency: Currency.usd,
      amount: 1500,
      date: DateTime(2026, 12, 2),
      note: 'Lunch',
    );

    expect(source.records, isEmpty);
    expect(source.balanceOf(Currency.usd), 5000);
    expect(destination.records.single.amount, 1500);
    expect(destination.records.single.note, 'Lunch');
    expect(destination.balanceOf(Currency.usd), 8500);
  });

  test('an edit that makes the destination balance negative is rejected', () {
    final source = accounts.createAccount(
      'Source',
      openingBalance: const {Currency.usd: 5000},
    );
    final destination = accounts.createAccount(
      'Destination',
      openingBalance: const {Currency.usd: 1000},
    );
    final record = records.addRecord(
      accountId: source.id,
      category: food,
      currency: Currency.usd,
      amount: 500,
      date: DateTime(2026, 12, 1),
    );

    expect(
      () => records.updateRecord(
        fromAccountId: source.id,
        recordId: record.id,
        accountId: destination.id,
        category: food,
        currency: Currency.usd,
        amount: 1500,
        date: DateTime(2026, 12, 1),
      ),
      throwsStateError,
    );
    expect(source.records.single.id, record.id);
    expect(destination.records, isEmpty);
  });
}
