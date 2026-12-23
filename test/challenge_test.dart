import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/app.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/category.dart';
import 'package:lomho_app/model/challenge.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/router.dart';
import 'package:lomho_app/service/app_services.dart';
import 'package:lomho_app/ui/screens/Challenges/widget/progress_card.dart';
import 'package:lomho_app/ui/widgets/dropdown_box.dart';
import 'package:lomho_app/ui/widgets/money_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_data.dart' show openingMoney;

void main() {
  final Category food = categories.first;
  late Account cash;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    accountService.deleteAllAccounts();
    challengeService.deleteAllChallenges();
    goalService.deleteAllGoals();
    cash = accountService.createAccount('Cash', openingBalance: openingMoney);
  });

  void spend(
    int amount,
    DateTime date, {
    Currency currency = Currency.usd,
    DateTime? recordedAt,
  }) {
    recordService.addRecord(
      accountId: cash.id,
      category: food,
      currency: currency,
      amount: amount,
      date: date,
      recordedAt: recordedAt ?? date,
    );
  }

  final december = DateTime(2026, 12); // the first day
  final decemberEnd = DateTime(2026, 12, 31, 23, 59);

  Challenge create(int limit, DateTime now, DateTime end) =>
      challengeService.createChallenge(
        name: 'Eat at home',
        category: food,
        currency: Currency.usd,
        limit: limit,
        now: now,
        end: end,
      );

  group('ChallengeService', () {
    final today = DateTime(2026, 12, 22);

    test('C1 counts one category from start to end, both currencies', () {
      spend(500, DateTime(2026, 12, 1)); // exactly the start
      spend(4100, decemberEnd, currency: Currency.khr); // exactly the end
      spend(700, DateTime(2026, 11, 30, 23, 59)); // too early
      spend(700, DateTime(2027, 1, 1)); // too late
      recordService.addRecord(
        accountId: cash.id,
        category: categories[1],
        currency: Currency.usd,
        amount: 900,
        date: today,
      );
      int spent(Currency currency) =>
          challengeService.getSpent(food, december, decemberEnd, currency);
      // 5 dollars + 4,100 riel (1 dollar)
      expect(spent(Currency.usd), 600);
      expect(spent(Currency.khr), 24600);
    });

    test('C2 ongoing, then completed after the end', () {
      final challenge = create(1000, today, decemberEnd);
      spend(700, DateTime(2026, 12, 21)); // before the challenge started
      spend(1000, today); // exactly the limit is allowed
      expect(
        challengeService.getStatus(challenge, decemberEnd),
        ChallengeStatus.ongoing,
      );
      expect(
        challengeService.getStatus(challenge, DateTime(2027, 1, 1)),
        ChallengeStatus.completed,
      );
    });

    test('C3 fails when the user spends more than the limit', () {
      final challenge = create(1000, today, decemberEnd);
      spend(1001, today);
      expect(
        challengeService.getStatus(challenge, today),
        ChallengeStatus.failed,
      );
    });

    test('C9 completed spending freezes against later additions and edits', () {
      final end = DateTime.now().subtract(const Duration(days: 1));
      final start = end.subtract(const Duration(days: 30));
      final challenge = create(2000, start, end);
      spend(500, end.subtract(const Duration(hours: 1)));
      spend(
        600,
        end.subtract(const Duration(hours: 1)),
        recordedAt: end.add(const Duration(seconds: 1)),
      );
      final original = cash.records.first;
      recordService.updateRecord(
        fromAccountId: cash.id,
        recordId: original.id,
        accountId: cash.id,
        category: food,
        currency: Currency.usd,
        amount: 1000,
        date: original.date,
      );

      expect(challenge.completedSpent, 500);
      expect(
        challengeService.getChallengeSpent(challenge, DateTime.now()),
        500,
      );
      expect(
        challengeService.getStatus(challenge, DateTime.now()),
        ChallengeStatus.completed,
      );
      final restored = Challenge.fromJson(challenge.toJson());
      expect(challengeService.getChallengeSpent(restored, DateTime.now()), 500);
    });

    test('C4 the text for the time left', () {
      expect(timeLeft(decemberEnd, today), '9 days left');
      expect(timeLeft(decemberEnd, DateTime(2026, 12, 30, 23)), '1 day left');
      expect(timeLeft(decemberEnd, DateTime(2026, 12, 31, 8)), 'Ends today');
    });

    test('C5 a wrong challenge is not created', () {
      expect(() => create(0, today, decemberEnd), throwsArgumentError);
      expect(() => create(1000, today, today), throwsArgumentError);
      create(1000, today, decemberEnd);
      expect(() => create(2000, today, decemberEnd), throwsStateError);
      // The first one is over, so a new one is fine
      create(1000, DateTime(2027, 1, 1), DateTime(2027, 1, 31));
      expect(challengeService.getAll().length, 2);
    });

    test('C8 data saved with a month still opens', () {
      final challenge = Challenge.fromJson({
        'id': '1',
        'category': 'food',
        'currency': 'usd',
        'limit': 1000,
        'month': '2026-12-01T00:00:00.000',
      });
      expect(challenge.name, 'Food');
      expect(challenge.start, december);
      expect(challenge.end, decemberEnd);
    });

    test('C6 delete one, then delete all', () {
      final challenge = create(1000, today, decemberEnd);
      create(1000, DateTime(2027, 1, 1), DateTime(2027, 1, 31));
      challengeService.deleteChallenge(challenge.id);
      expect(challengeService.getAll().length, 1);
      challengeService.deleteAllChallenges();
      expect(challengeService.getAll(), isEmpty);
    });
  });

  testWidgets('C7 create with errors, then the card, then delete', (
    tester,
  ) async {
    Future<void> tapText(String text) async {
      await tester.ensureVisible(find.text(text).last); // scrolls to it
      await tester.pumpAndSettle();
      await tester.tap(find.text(text).last);
      await tester.pumpAndSettle();
    }

    spend(400, DateTime.now());
    router.go('/home');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tapText('Challenge');
    expect(find.text('No challenge yet. Tap Create to add one.'), findsOne);

    await tapText('Create');
    await tapText('Create');
    expect(find.text('Name is required'), findsOne);
    expect(find.text('Choose a category'), findsOne);
    expect(find.text('Amount is required'), findsOne);
    await tester.tap(find.byType(DropdownBox<Category>));
    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsNothing); // only expenses
    await tapText('Food');
    await tester.enterText(find.byType(MoneyField), '3');
    await tester.pumpAndSettle();
    expect(find.text('You already spent \$4.00 today'), findsOne);
    await tester.enterText(find.byType(MoneyField), '10');
    // The two boxes of the time dialog: hour and minute
    final timeBoxes = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    // An end that is already over
    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle();
    await tapText('${DateTime.now().day}');
    await tapText('OK');
    await tester.tap(find.byIcon(Icons.access_time));
    await tester.pumpAndSettle();
    await tester.enterText(timeBoxes.at(0), '12');
    await tester.enterText(timeBoxes.at(1), '00');
    await tapText('AM');
    await tapText('OK');
    await tapText('Create');
    expect(find.text('Choose a time after now'), findsOne);
    await tester.tap(find.byIcon(Icons.access_time));
    await tester.pumpAndSettle();
    await tester.enterText(timeBoxes.at(0), '11');
    await tester.enterText(timeBoxes.at(1), '59');
    await tapText('PM');
    await tapText('OK');

    await tester.enterText(find.byType(TextFormField).first, 'Eat at home');
    await tester.enterText(find.byType(TextFormField).last, 'Cook dinner');
    await tapText('Create');

    expect(find.text('1 challenge'), findsOne);
    expect(find.text('Eat at home'), findsOne);
    expect(find.text('Food  |  Cook dinner'), findsOne);
    expect(find.text('\$4.00 / \$10.00'), findsOne);
    expect(find.text('\$6.00 left'), findsOne);
    expect(find.text('Ongoing'), findsOne);
    expect(find.text('Ends today'), findsOne);

    // Over the limit: the card stops at the limit
    spend(900, DateTime.now());
    await tapText('Account');
    await tapText('Challenge');
    expect(find.text('\$10.00 / \$10.00'), findsOne);
    expect(find.text('Over the limit'), findsOne);
    expect(find.text('Failed'), findsOne);
    expect(find.text('Finished'), findsOne);
    expect(find.text('Ends today'), findsNothing);

    await tapText('Create'); // the same category again
    await tester.tap(find.byType(DropdownBox<Category>));
    await tester.pumpAndSettle();
    await tapText('Food');
    await tapText('Create');
    expect(find.text('This category already has a challenge'), findsOne);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete challenge'));
    await tester.pumpAndSettle();
    await tapText('Back');
    expect(find.text('Eat at home'), findsOne);
    await tester.tap(find.byTooltip('Delete challenge'));
    await tester.pumpAndSettle();
    await tapText('Confirm');
    expect(find.text('Eat at home'), findsNothing);
  });
}
