import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/model/currency.dart';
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
