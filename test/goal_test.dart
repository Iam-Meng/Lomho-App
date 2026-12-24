import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/app.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/category.dart';
import 'package:lomho_app/model/challenge.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/model/saving_goal.dart';
import 'package:lomho_app/router.dart';
import 'package:lomho_app/service/app_services.dart';
import 'package:lomho_app/service/storage_service.dart';
import 'package:lomho_app/ui/widgets/dropdown_box.dart';
import 'package:lomho_app/ui/widgets/money_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_data.dart' show openingMoney;

void main() {
  late Account cash;
  late Account savings;

  final today = DateTime(2026, 12, 22);
  final end = DateTime(2026, 12, 31, 23, 59);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    accountService.deleteAllAccounts();
    challengeService.deleteAllChallenges();
    goalService.deleteAllGoals();
    cash = accountService.createAccount('Cash', openingBalance: openingMoney);
    savings = accountService.createAccount('Bank', type: AccountType.saving);
  });

  // The user adds an income to the Saving account
  void saveMoney(int amount, [Currency currency = Currency.usd]) =>
      recordService.addRecord(
        accountId: savings.id,
        category: categories.firstWhere((c) => c.type == RecordType.income),
        currency: currency,
        amount: amount,
        date: today,
      );

  test('G1 an income moves the goal, both currencies count', () {
    final goal = goalService.saveGoal(
      name: 'Laptop',
      accountId: savings.id,
      currency: Currency.usd,
      target: 2000,
      now: today,
      end: end,
    );
    saveMoney(1500);
    expect(goalService.getSaved(savings.id, Currency.usd), 1500);
    expect(goalService.getStatus(goal, today), ChallengeStatus.ongoing);
    saveMoney(20500, Currency.khr); // 5 dollars
    expect(goalService.getStatus(goal, today), ChallengeStatus.completed);
  });

  test('G7 a finished goal stops counting', () {
    SavingGoal create() => goalService.saveGoal(
      name: 'Laptop',
      accountId: savings.id,
      currency: Currency.usd,
      target: 2000,
      now: today,
      end: end,
    );
    void add(int amount, Category category) => recordService.addRecord(
      accountId: savings.id,
      category: category,
      currency: Currency.usd,
      amount: amount,
      date: today,
    );
    final income = categories.firstWhere((c) => c.type == RecordType.income);

    // Reached, then the money is spent before the user opens Challenges
    SavingGoal goal = create();
    add(5000, income);
    add(4500, categories.first);
    expect(goalService.getGoalSaved(goal, today), 2000); // only the target
    expect(goalService.getStatus(goal, today), ChallengeStatus.completed);
    goal = SavingGoal.fromJson(goal.toJson()); // also after a restart
    expect(goal.finishedSaved, 2000);

    // Not reached in time: money saved later does not change it
    goalService.deleteAllGoals();
    goal = create();
    final later = DateTime(2027, 1, 1);
    expect(goalService.getStatus(goal, later), ChallengeStatus.failed);
    add(5000, income);
    expect(goalService.getGoalSaved(goal, later), 500);
    expect(goalService.getStatus(goal, later), ChallengeStatus.failed);
  });

  test('G2 a wrong goal is not created', () {
    void create(String accountId, int target) => goalService.saveGoal(
      name: 'Laptop',
      accountId: accountId,
      currency: Currency.usd,
      target: target,
      now: today,
      end: end,
    );
    expect(() => create(savings.id, 0), throwsArgumentError);
    expect(() => create(cash.id, 2000), throwsArgumentError); // not Saving
    create(savings.id, 2000);
    expect(() => create(savings.id, 3000), throwsStateError);
  });

  test('G3 an account with a goal cannot be deleted or change type', () {
    final goal = goalService.saveGoal(
      name: 'Laptop',
      accountId: savings.id,
      currency: Currency.usd,
      target: 2000,
      now: today,
      end: end,
    );
    void changeToCash() => accountService.updateAccount(
      savings.id,
      name: 'Savings',
      balance: {},
      type: AccountType.cash,
      currency: Currency.usd,
      isDefault: false,
    );
    expect(() => accountService.deleteAccount(savings.id), throwsStateError);
    expect(changeToCash, throwsStateError);
    goalService.deleteGoal(goal.id);
    changeToCash();
    accountService.deleteAccount(savings.id);
    expect(accountService.getAll().length, 1);
  });

  test(
    'G4 goals are saved, and older data without goals still opens',
    () async {
      goalService.saveGoal(
        name: 'Laptop',
        accountId: savings.id,
        currency: Currency.khr,
        target: 2000,
        now: today,
        end: end,
        note: 'For school',
      );
      await pumpEventQueue();
      final reopened = StorageService();
      await reopened.load();
      final goal = reopened.goals.single;
      expect(goal.name, 'Laptop');
      expect(goal.accountId, savings.id);
      expect(goal.currency, Currency.khr);
      expect(goal.target, 2000);
      expect(goal.note, 'For school');
      expect(goal.end, end);

      SharedPreferences.setMockInitialValues({
        'lomho_data': '{"counter":3,"accounts":[],"challenges":[]}',
      });
      await reopened.load();
      expect(reopened.goals, isEmpty);
    },
  );

  test('G8 edit a goal, and a later start does not count yet', () {
    final goal = goalService.saveGoal(
      name: 'Laptop',
      accountId: savings.id,
      currency: Currency.usd,
      target: 2000,
      now: today,
      end: end,
    );
    void edit(int target, DateTime start) => goalService.saveGoal(
      id: goal.id,
      name: 'Phone',
      accountId: savings.id, // its own account is fine
      currency: Currency.usd,
      target: target,
      now: today,
      start: start,
      end: end,
    );
    edit(1000, DateTime(2026, 12, 25));
    saveMoney(1500); // reached, but not started
    final changed = goalService.getAll().single;
    expect(changed.id, goal.id);
    expect(changed.name, 'Phone');
    expect(goalService.getStatus(changed, today), ChallengeStatus.upcoming);
    expect(changed.finishedSaved, isNull);
    expect(
      goalService.getStatus(changed, DateTime(2026, 12, 25)),
      ChallengeStatus.completed,
    );
    edit(5000, today); // still upcoming today, so it can change
  });

  test('G9 a finished goal cannot change, older data gets a start', () {
    final goal = goalService.saveGoal(
      name: 'Laptop',
      accountId: savings.id,
      currency: Currency.usd,
      target: 1000,
      now: today,
      end: end,
    );
    saveMoney(1500);
    expect(
      () => goalService.saveGoal(
        id: goal.id,
        name: 'Laptop',
        accountId: savings.id,
        currency: Currency.usd,
        target: 9000,
        now: today,
        start: today,
        end: end,
      ),
      throwsStateError,
    );
    final json = goal.toJson()..remove('start');
    final old = SavingGoal.fromJson(json);
    expect(old.start.isBefore(old.end), isTrue);
    expect(old.isUpcoming(DateTime.now()), isFalse);
  });

  testWidgets('G10 tap a goal to edit it', (tester) async {
    saveMoney(500);
    final now = DateTime.now();
    goalService.saveGoal(
      name: 'Laptop',
      accountId: savings.id,
      currency: Currency.usd,
      target: 2000,
      now: now,
      end: DateTime(now.year + 1),
    );
    router.go('/challenges');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laptop'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Challenge'), findsOne);
    await tester.enterText(find.byType(MoneyField), '30');
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('\$5.00 / \$30.00'), findsOne);
  });

  testWidgets('G5 create with errors, then the card, then delete', (
    tester,
  ) async {
    Future<void> tapText(String text) async {
      await tester.pumpAndSettle(); // the text box scrolls first
      await tester.ensureVisible(find.text(text).last); // scrolls to it
      await tester.pumpAndSettle();
      await tester.tap(find.text(text).last);
      await tester.pumpAndSettle();
    }

    tester.view.physicalSize = const Size(390, 763);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    saveMoney(500);
    router.go('/challenges');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tapText('Create');
    await tapText('Create');
    expect(find.text('Choose a category'), findsOne);

    // Changing the type hides the errors, but keeps the name and the note
    await tester.enterText(find.byType(TextFormField).last, 'My note');
    await tapText('Saving Goal');
    expect(find.text('Name is required'), findsNothing);
    expect(find.text('My note'), findsOne);
    await tapText('Create');
    expect(find.text('Name is required'), findsOne);
    expect(find.text('Choose an account'), findsOne);
    expect(find.text('Amount is required'), findsOne);

    await tester.tap(find.byType(DropdownBox<String>));
    await tester.pumpAndSettle();
    expect(find.text('Cash'), findsNothing); // only Saving accounts
    await tapText('Bank');
    await tester.enterText(find.byType(TextFormField).first, 'Laptop');
    await tester.enterText(find.byType(MoneyField), '5');
    await tester.pumpAndSettle();
    expect(find.text('You already have \$5.00'), findsOne);
    await tester.enterText(find.byType(MoneyField), '20');
    await tapText('Create');

    expect(find.text('Laptop'), findsOne);
    expect(find.text('\$5.00 / \$20.00'), findsOne);
    expect(find.text('\$15.00 to go'), findsOne);
    expect(find.text('Bank  |  My note'), findsOne);

    // More money than the target: the card stops at the target
    saveMoney(2500);
    await tapText('Account');
    await tapText('Challenge');
    expect(find.text('\$20.00 / \$20.00'), findsOne);
    expect(find.text('Target reached'), findsOne);
    expect(find.text('Completed'), findsOne);
    expect(find.text('Finished'), findsOne);

    await tester.tap(find.byTooltip('Delete challenge'));
    await tester.pumpAndSettle();
    await tapText('Confirm');
    expect(find.text('Laptop'), findsNothing);
  });

  testWidgets('G6 without a Saving account the form says what to do', (
    tester,
  ) async {
    accountService.deleteAccount(savings.id);
    router.go('/create-challenge');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saving Goal'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create'));
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Create a Saving account first'), findsOne);
  });
}
