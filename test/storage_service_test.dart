import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/main.dart' as app;
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/category.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/router.dart';
import 'package:lomho_app/service/account_service.dart';
import 'package:lomho_app/service/category_service.dart';
import 'package:lomho_app/service/challenge_service.dart';
import 'package:lomho_app/service/record_service.dart';
import 'package:lomho_app/service/storage_service.dart';
import 'package:lomho_app/ui/screens/Homes/home_screen.dart';
import 'package:lomho_app/ui/screens/Welcome/welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_data.dart' show openingMoney;

void main() {
  final Category food = categories.first;
  final today = DateTime(2026, 12, 22, 14, 30);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  /// Reads the device with a new storage, like opening the app again.
  Future<StorageService> reopen() async {
    await pumpEventQueue(); // lets the last save finish
    final storage = StorageService();
    await storage.load();
    return storage;
  }

  test('accounts, records and challenges are still there', () async {
    final storage = StorageService();
    final accounts = AccountService(storage);
    final cash = accounts.createAccount(
      'Cash',
      openingBalance: openingMoney,
      type: AccountType.cash,
      currency: Currency.khr,
      isDefault: true,
    );
    RecordService(storage).addRecord(
      accountId: cash.id,
      category: food,
      currency: Currency.usd,
      amount: 250,
      date: today,
      note: 'Lunch ៛',
    );
    ChallengeService(storage, accounts).createChallenge(
      name: 'Eat at home',
      category: food,
      currency: Currency.usd,
      limit: 5000,
      now: today,
      end: DateTime(2026, 12, 31, 20, 15),
      note: 'Cook dinner',
    );

    final reopened = await reopen();

    final account = reopened.accounts.single;
    expect(account.name, 'Cash');
    expect(account.type, AccountType.cash);
    expect(account.currency, Currency.khr);
    expect(account.isDefault, isTrue);
    expect(account.balanceOf(Currency.usd), 9750);
    expect(account.balanceOf(Currency.khr), 400000);

    final record = account.records.single;
    expect(record.category, food);
    expect(record.date, today);
    expect(record.note, 'Lunch ៛');

    final challenge = reopened.challenges.single;
    expect(challenge.category, food);
    expect(challenge.name, 'Eat at home');
    expect(challenge.note, 'Cook dinner');
    expect(challenge.limit, 5000);
    expect(challenge.start, DateTime(2026, 12, 22));
    expect(challenge.end, DateTime(2026, 12, 31, 20, 15));
  });

  test('every change is saved, not only new things', () async {
    final storage = StorageService();
    final accounts = AccountService(storage);
    final records = RecordService(storage);
    final challenges = ChallengeService(storage, accounts);
    final cash = accounts.createAccount('Cash', openingBalance: openingMoney);
    final bank = accounts.createAccount('Bank');
    final old = accounts.createAccount('Old');
    accounts.deleteAccount(old.id);
    accounts.transfer(
      fromId: cash.id,
      toId: bank.id,
      fromCurrency: Currency.usd,
      toCurrency: Currency.usd,
      amount: 1000,
    );
    var reopened = await reopen();
    expect(reopened.accounts.length, 2);
    expect(reopened.accounts[0].balanceOf(Currency.usd), 9000);
    expect(reopened.accounts[1].balanceOf(Currency.usd), 1000);

    accounts.updateAccount(
      bank.id,
      name: 'ABA',
      balance: {Currency.usd: 2000},
      type: AccountType.saving,
      currency: Currency.usd,
      isDefault: true,
    );
    final record = records.addRecord(
      accountId: cash.id,
      category: food,
      currency: Currency.usd,
      amount: 100,
      date: today,
    );
    records.deleteRecord(cash.id, record.id);
    final challenge = challenges.createChallenge(
      name: 'Eat at home',
      category: food,
      currency: Currency.usd,
      limit: 5000,
      now: today,
      end: DateTime(2026, 12, 31, 20, 15),
    );
    challenges.deleteChallenge(challenge.id);
    reopened = await reopen();
    expect(reopened.accounts[1].name, 'ABA');
    expect(reopened.accounts[1].balanceOf(Currency.usd), 2000);
    expect(reopened.accounts[0].records, isEmpty);
    expect(reopened.challenges, isEmpty);
  });

  test('a new id never repeats an old one after reopening', () async {
    final first = AccountService(StorageService()).createAccount('Cash');
    final reopened = await reopen();
    final second = AccountService(reopened).createAccount('Bank');
    expect(second.id, isNot(first.id));
  });

  test('custom categories persist with records and challenges', () async {
    final storage = StorageService();
    final accounts = AccountService(storage);
    final categoriesService = CategoryService(storage);
    final cash = accounts.createAccount('Cash', openingBalance: openingMoney);
    final pets = categoriesService.createCategory('Pets', RecordType.expense);
    RecordService(storage).addRecord(
      accountId: cash.id,
      category: pets,
      currency: Currency.usd,
      amount: 100,
      date: today,
    );
    ChallengeService(storage, accounts).createChallenge(
      name: 'Pet supplies',
      category: pets,
      currency: Currency.usd,
      limit: 500,
      now: today,
      end: DateTime(2026, 12, 31, 20, 15),
    );

    final reopened = await reopen();
    final restoredCategory = CategoryService(reopened)
        .getAll()
        .singleWhere((category) => category.name == 'Pets');
    expect(reopened.accounts.single.records.single.category, restoredCategory);
    expect(reopened.challenges.single.category, restoredCategory);
  });

  testWidgets('opens on Welcome the first time, then on Home', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);

    SharedPreferences.setMockInitialValues({
      'first_name': 'Dara',
      'last_name': 'Sok',
    });
    router.go('/');
    await app.main();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
