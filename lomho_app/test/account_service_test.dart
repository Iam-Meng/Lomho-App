import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/category.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/model/money.dart';
import 'package:lomho_app/model/money_record.dart';
import 'package:lomho_app/model/savings_goal.dart';
import 'package:lomho_app/service/account_service.dart';
import 'package:lomho_app/service/storage_service.dart';

import 'test_data.dart';

void main() {
  late StorageService storage;
  late AccountService service;

  // A fresh copy of the 4 sample accounts before EVERY test,
  // so one test can never break another.
  setUp(() {
    storage = sampleStorage();
    service = AccountService(storage);
  });

  group('AccountService', () {
    test('20 addAccount: the first account becomes the default (Normal)', () {
      final empty = StorageService();
      final emptyService = AccountService(empty);

      final cash = emptyService.addAccount(
        name: 'Cash',
        type: AccountType.cash,
        usd: 4520,
      );

      expect(empty.settings.defaultAccount, same(cash));
      expect(cash.balanceOf(Currency.usd).amount, 4520); // $45.20
      expect(cash.balanceOf(Currency.riel).amount, 0);
    });

    test('21 addAccount: "cash" when "Cash" exists is refused (Invalid)', () {
      expect(
        () => service.addAccount(name: 'cash', type: AccountType.cash),
        throwsStateError,
      );
      expect(storage.accounts.length, 4); // nothing was saved
    });

    test('22 addAccount: empty name and a negative balance (Invalid)', () {
      expect(
        () => service.addAccount(name: '   ', type: AccountType.cash),
        throwsArgumentError,
      );
      expect(
        () => service.addAccount(
          name: 'Wallet',
          type: AccountType.cash,
          riel: -1,
        ),
        throwsArgumentError,
      );
      expect(storage.accounts.length, 4);
    });

    test('23 addAccount: a Bank account with a savings goal (Invalid)', () {
      final goal = SavingsGoal(
        name: 'Phone',
        target: Money(amount: 30000, currency: Currency.usd),
      );
      expect(
        () => service.addAccount(
          name: 'Visa',
          type: AccountType.bank,
          goal: goal,
        ),
        throwsArgumentError,
      );
      expect(storage.accounts.length, 4);
    });

    test('24 setDefault: make Savings the default (Normal)', () {
      final savings = accountNamed(storage, 'Savings');

      service.setDefault(savings);

      expect(storage.settings.defaultAccount, same(savings));
    });

    test('25 deleteAccount: ACLEDA after a record used it (Business rule)', () {
      final acleda = accountNamed(storage, 'ACLEDA');
      storage.records.add(
        MoneyRecord(
          id: 'r1',
          type: RecordType.expense,
          money: Money(amount: 5000, currency: Currency.riel),
          category: expenseCategories.first,
          account: acleda,
          dateTime: DateTime(2026, 11, 1),
          rate: defaultRate,
        ),
      );

      expect(() => service.deleteAccount(acleda), throwsStateError);
      expect(storage.accounts.length, 4); // ACLEDA is still there
    });

    test(
      '26 deleteAccount: deleting the default makes ABA the default (Special)',
      () {
        final cash = accountNamed(storage, 'Cash');
        final aba = accountNamed(storage, 'ABA');
        expect(storage.settings.defaultAccount, same(cash));

        service.deleteAccount(cash);

        expect(storage.accounts.length, 3);
        expect(storage.settings.defaultAccount, same(aba));
      },
    );

    test(
      '27 goalProgress: Savings holds \$60 of a \$500 goal = 12% (Normal)',
      () {
        final savings = accountNamed(storage, 'Savings');

        final progress = savings.goalProgress(defaultRate);

        expect(progress, closeTo(0.12, 0.0001));
      },
    );

    test('28 setGoal: a goal target of \$0 is refused (Invalid)', () {
      final savings = accountNamed(storage, 'Savings');
      final zeroGoal = SavingsGoal(
        name: 'Nothing',
        target: Money(amount: 0, currency: Currency.usd),
      );

      expect(() => service.setGoal(savings, zeroGoal), throwsArgumentError);
      expect(savings.goal!.name, 'New laptop'); // the old goal is unchanged
    });

    test(
      '29 netWorth: \$45.20 + ៛63,000 = \$60.57 at \$1 = ៛4,100 (Special)',
      () {
        final onlyCash = StorageService();
        AccountService(onlyCash).addAccount(
          name: 'Cash',
          type: AccountType.cash,
          usd: 4520,
          riel: 63000,
        );

        final worth = AccountService(onlyCash).netWorth(Currency.usd);

        expect(worth.amount, 6057); // cents
        expect(worth.currency, Currency.usd);
      },
    );
  });
}
